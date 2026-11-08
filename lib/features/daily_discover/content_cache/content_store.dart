// lib/features/daily_discover/content_cache/content_store.dart
//
// Small on-device persistence for Daily Discover: cached API responses (with fetch time), request rate
// limits, favourites and recently viewed. Everything lives in SharedPreferences under `discover.*`; nothing
// leaves the device. Tests use [MemoryKeyValueStore].

import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

/// Preferences-backed store. Storage failures are contained: reads return null and writes are dropped,
/// so Daily Discover degrades (no favourites/cache) instead of breaking Home.
class PrefsKeyValueStore implements KeyValueStore {
  const PrefsKeyValueStore();

  @override
  Future<String?> getString(String key) async {
    try {
      return (await SharedPreferences.getInstance()).getString(key);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> setString(String key, String value) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key, value);
    } on Object {
      // Non-fatal: the value just is not remembered.
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      await (await SharedPreferences.getInstance()).remove(key);
    } on Object {
      // Non-fatal.
    }
  }
}

class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> data = {};

  @override
  Future<String?> getString(String key) async => data[key];

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}

class CachedEntry {
  const CachedEntry(this.fetchedAt, this.data);
  final DateTime fetchedAt;
  final Object? data;

  Duration age(DateTime now) => now.difference(fetchedAt);
}

/// JSON payloads keyed by name, stamped with the time they were fetched.
class ContentCache {
  ContentCache(this._store);
  final KeyValueStore _store;

  static String _k(String key) => 'discover.cache.$key';

  Future<CachedEntry?> read(String key) async {
    final raw = await _store.getString(_k(key));
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return CachedEntry(DateTime.fromMillisecondsSinceEpoch(j['t'] as int), j['d']);
    } on Object {
      await _store.remove(_k(key)); // corrupt entry: drop it rather than crash
      return null;
    }
  }

  Future<void> write(String key, Object? data, DateTime at) =>
      _store.setString(_k(key), jsonEncode({'t': at.millisecondsSinceEpoch, 'd': data}));

  Future<void> remove(String key) => _store.remove(_k(key));
}

/// Per-key request budget: at most one call per [minInterval] and [dailyCap] calls per calendar day.
/// Persisted, so restarting the app does not reset the budget.
class RateLimiter {
  RateLimiter(this._store, {required this.minInterval, required this.dailyCap});

  final KeyValueStore _store;
  final Duration minInterval;
  final int dailyCap;

  static String _k(String key) => 'discover.rate.$key';

  Future<({int day, int count, int last})> _state(String key) async {
    final raw = await _store.getString(_k(key));
    if (raw == null) return (day: 0, count: 0, last: 0);
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (day: j['day'] as int, count: j['count'] as int, last: j['last'] as int);
    } on Object {
      return (day: 0, count: 0, last: 0);
    }
  }

  static int _day(DateTime t) => t.year * 10000 + t.month * 100 + t.day;

  /// When the next call is allowed (null = now).
  Future<DateTime?> nextAllowed(String key, DateTime now) async {
    final s = await _state(key);
    final count = s.day == _day(now) ? s.count : 0;
    if (count >= dailyCap) return DateTime(now.year, now.month, now.day + 1);
    final next = DateTime.fromMillisecondsSinceEpoch(s.last).add(minInterval);
    return next.isAfter(now) ? next : null;
  }

  /// Records a call if allowed. Returns false (and records nothing) when over budget.
  Future<bool> tryAcquire(String key, DateTime now) async {
    if (await nextAllowed(key, now) != null) return false;
    final s = await _state(key);
    final count = s.day == _day(now) ? s.count : 0;
    await _store.setString(_k(key), jsonEncode({'day': _day(now), 'count': count + 1, 'last': now.millisecondsSinceEpoch}));
    return true;
  }
}

enum SavedKind { wish, quote }

/// A piece of content in a specific design — what users favourite and what "recently viewed" lists.
class SavedDesignRef extends Equatable {
  const SavedDesignRef(this.kind, this.contentId, this.templateId);

  final SavedKind kind;

  /// Wish id (`diwali#2`) or quote id (`motivation#4`).
  final String contentId;
  final String templateId;

  String get key => '${kind.name}|$contentId|$templateId';

  static SavedDesignRef? parse(String key) {
    final p = key.split('|');
    if (p.length != 3) return null;
    final kind = SavedKind.values.where((k) => k.name == p[0]).firstOrNull;
    return kind == null ? null : SavedDesignRef(kind, p[1], p[2]);
  }

  @override
  List<Object?> get props => [kind, contentId, templateId];
}

/// Favourites (max [maxFavourites]) and recently viewed (max [maxRecent], newest first).
class UserCollections {
  UserCollections(this._store);
  final KeyValueStore _store;

  static const maxFavourites = 200;
  static const maxRecent = 30;
  static const _fav = 'discover.favourites';
  static const _recent = 'discover.recent';

  Future<List<SavedDesignRef>> _load(String k) async {
    final raw = await _store.getString(k);
    if (raw == null) return [];
    try {
      return [
        for (final s in jsonDecode(raw) as List)
          ?SavedDesignRef.parse(s as String),
      ];
    } on Object {
      return [];
    }
  }

  Future<void> _save(String k, List<SavedDesignRef> list) => _store.setString(k, jsonEncode([for (final r in list) r.key]));

  Future<List<SavedDesignRef>> favourites() => _load(_fav);
  Future<List<SavedDesignRef>> recent() => _load(_recent);

  Future<bool> isFavourite(SavedDesignRef r) async => (await favourites()).contains(r);

  /// Toggles and returns the new state.
  Future<bool> toggleFavourite(SavedDesignRef r) async {
    final list = await favourites();
    final on = !list.remove(r);
    if (on) list.insert(0, r);
    await _save(_fav, list.take(maxFavourites).toList());
    return on;
  }

  Future<void> addRecent(SavedDesignRef r) async {
    final list = await recent()
      ..remove(r)
      ..insert(0, r);
    await _save(_recent, list.take(maxRecent).toList());
  }

  Future<void> clearRecent() => _store.remove(_recent);
}
