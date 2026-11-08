// lib/features/ads/data/ad_counter_store.dart
//
// Persists the ad frequency counters (daily counts, last full-screen time, ad-free window) so limits survive
// app restarts. Local only; nothing here leaves the device.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AdCounterStore {
  /// The saved state, or null if there is none or it cannot be read. Never throws.
  Future<Map<String, Object?>?> read();

  /// Saves [state]. Never throws (a failed write keeps the in-memory counts for this session).
  Future<void> write(Map<String, Object?> state);
}

class SharedPrefsAdCounterStore implements AdCounterStore {
  const SharedPrefsAdCounterStore();

  static const key = 'ad_frequency_v1';

  @override
  Future<Map<String, Object?>?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, Object?> state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(state));
    } catch (_) {
      // Non-fatal: limits still apply for this session.
    }
  }
}

/// In-memory store for tests.
class MemoryAdCounterStore implements AdCounterStore {
  MemoryAdCounterStore([this.data]);

  Map<String, Object?>? data;
  int writes = 0;

  @override
  Future<Map<String, Object?>?> read() async => data == null ? null : Map.of(data!);

  @override
  Future<void> write(Map<String, Object?> state) async {
    writes++;
    data = Map.of(state);
  }
}
