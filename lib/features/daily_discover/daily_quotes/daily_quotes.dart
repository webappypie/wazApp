// lib/features/daily_discover/daily_quotes/daily_quotes.dart
//
// Bundled daily quotes (assets/discover/quotes.json) and the date-based rotation.
//
// Rotation: each day gets a deterministic order for every category (seeded by the date), so the featured
// item changes every day and is stable within a day — except that each Home visit advances one step
// ([visit]), so reopening Home does not show the identical card every time.

import 'dart:convert';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../festival_wishes/wishes.dart';

class QuoteCategory extends Equatable {
  const QuoteCategory({required this.id, required this.name, required this.items});

  final String id;
  final BilingualText name;
  final List<Quote> items;

  @override
  List<Object?> get props => [id];
}

class Quote extends Equatable {
  const Quote(this.id, this.categoryId, this.text);

  /// `<category>#<index>`.
  final String id;
  final String categoryId;
  final BilingualText text;

  @override
  List<Object?> get props => [id];
}

class QuoteLibrary {
  QuoteLibrary(this.categories);

  final List<QuoteCategory> categories;

  factory QuoteLibrary.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    return QuoteLibrary([
      for (final c in j['categories'] as List)
        () {
          final m = c as Map<String, dynamic>;
          final id = m['id'] as String;
          final items = m['items'] as List;
          return QuoteCategory(
            id: id,
            name: BilingualText(m['en'] as String, m['hi'] as String),
            items: [
              for (var i = 0; i < items.length; i++)
                Quote('$id#$i', id, BilingualText((items[i] as Map)['en'] as String, (items[i] as Map)['hi'] as String)),
            ],
          );
        }(),
    ]);
  }

  QuoteCategory? byId(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Quote? quoteById(String id) {
    final c = byId(id.split('#').first);
    if (c == null) return null;
    for (final q in c.items) {
      if (q.id == id) return q;
    }
    return null;
  }
}

/// Day number used as the rotation seed (local calendar date, timezone-independent arithmetic).
int dayIndex(DateTime d) => DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

/// The category order for a day: a seeded shuffle of the list.
List<T> dailyOrder<T>(List<T> items, DateTime day, {String salt = ''}) {
  final seed = dayIndex(day) * 7919 + salt.codeUnits.fold<int>(0, (a, b) => a * 31 + b);
  final list = [...items]..shuffle(math.Random(seed & 0x7fffffff));
  return list;
}

/// The featured item for [day] and the n-th Home [visit] that day.
T dailyPick<T>(List<T> items, DateTime day, {String salt = '', int visit = 0}) {
  final order = dailyOrder(items, day, salt: salt);
  return order[visit % order.length];
}

/// Category that suits the time of day / week, used to pick "Your Daily Dose".
String timelyCategory(DateTime now) {
  if (now.hour >= 4 && now.hour < 11) return 'good_morning';
  if (now.hour >= 21 || now.hour < 4) return 'good_night';
  if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) return 'weekend';
  return 'motivation';
}
