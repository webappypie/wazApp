// lib/features/daily_discover/festival_calendar/festival_calendar.dart
//
// Festival metadata and date rules, loaded from assets/discover/festivals.json.
// Three kinds of rule:
//   fixed       same Gregorian date every year (Independence Day, Christmas)
//   nthWeekday  e.g. 2nd Sunday of May (Mother's Day)
//   lunar       reviewed per-year dates only. A year that has not been reviewed yields NO date — the
//               app never extrapolates a lunar/Islamic date (they move 10–20 days a year).
//   evergreen   no date (Birthday, Anniversary): always available, never "upcoming".

import 'dart:convert';

import 'package:equatable/equatable.dart';

enum FestivalRule { fixed, nthWeekday, lunar, evergreen }

class Festival extends Equatable {
  const Festival({
    required this.id,
    required this.nameEn,
    required this.nameHi,
    required this.greetEn,
    required this.greetHi,
    required this.rule,
    this.month,
    this.day,
    this.weekday,
    this.n,
    this.dates = const {},
    this.tentativeYears = const {},
    this.days = 1,
    this.major = false,
    this.leadDays,
    this.region,
    this.note,
  });

  final String id;
  final String nameEn;
  final String nameHi;
  final String greetEn;
  final String greetHi;
  final FestivalRule rule;
  final int? month;
  final int? day;

  /// ISO weekday (1 = Monday … 7 = Sunday) and occurrence for [FestivalRule.nthWeekday].
  final int? weekday;
  final int? n;

  /// Reviewed start dates for [FestivalRule.lunar], keyed by year.
  final Map<int, DateTime> dates;

  /// Years whose date is an estimate (moon sighting).
  final Set<int> tentativeYears;

  /// Length of the observance (Navratri 9, Ramadan 30).
  final int days;
  final bool major;

  /// How many days ahead the festival starts being promoted on Home.
  final int? leadDays;
  final String? region;
  final String? note;

  int get lead => leadDays ?? (major ? 21 : 7);
  bool get isEvergreen => rule == FestivalRule.evergreen;

  /// Start date in [year], or null when the rule cannot give a verified date for that year.
  DateTime? startIn(int year) {
    switch (rule) {
      case FestivalRule.fixed:
        return DateTime(year, month!, day!);
      case FestivalRule.nthWeekday:
        final first = DateTime(year, month!, 1);
        final offset = (weekday! - first.weekday + 7) % 7;
        return DateTime(year, month!, 1 + offset + (n! - 1) * 7);
      case FestivalRule.lunar:
        return dates[year];
      case FestivalRule.evergreen:
        return null;
    }
  }

  factory Festival.fromJson(Map<String, dynamic> j) {
    final rule = FestivalRule.values.byName(j['rule'] as String);
    final rawDates = (j['dates'] as Map<String, dynamic>?) ?? const {};
    final dates = <int, DateTime>{};
    rawDates.forEach((y, v) {
      final d = DateTime.parse(v as String);
      if (d.year != int.parse(y)) throw FormatException('Festival ${j['id']}: date $v filed under $y');
      dates[d.year] = DateTime(d.year, d.month, d.day);
    });
    return Festival(
      id: j['id'] as String,
      nameEn: j['en'] as String,
      nameHi: j['hi'] as String,
      greetEn: j['greetEn'] as String,
      greetHi: j['greetHi'] as String,
      rule: rule,
      month: j['month'] as int?,
      day: j['day'] as int?,
      weekday: j['weekday'] as int?,
      n: j['n'] as int?,
      dates: dates,
      tentativeYears: {for (final y in (j['tentative'] as List? ?? const [])) int.parse(y as String)},
      days: j['days'] as int? ?? 1,
      major: j['major'] as bool? ?? false,
      leadDays: j['lead'] as int?,
      region: j['region'] as String?,
      note: j['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [id];
}

/// One dated occurrence of a festival.
class FestivalOccurrence extends Equatable {
  const FestivalOccurrence(this.festival, this.start, {this.tentative = false});

  final Festival festival;
  final DateTime start;
  final bool tentative;

  DateTime get end => DateTime(start.year, start.month, start.day + festival.days - 1);

  bool isOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(start) && !d.isAfter(end);
  }

  /// Whole days from [today] to the start (0 = today or in progress, negative never returned by queries).
  int daysFrom(DateTime today) => DateTime.utc(start.year, start.month, start.day)
      .difference(DateTime.utc(today.year, today.month, today.day))
      .inDays;

  @override
  List<Object?> get props => [festival.id, start];
}

class FestivalCalendar {
  FestivalCalendar(this.festivals, {required this.coverageYears, required this.reviewedOn});

  final List<Festival> festivals;
  final List<int> coverageYears;
  final DateTime reviewedOn;

  factory FestivalCalendar.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final list = [for (final f in j['festivals'] as List) Festival.fromJson(f as Map<String, dynamic>)];
    final ids = <String>{};
    for (final f in list) {
      if (!ids.add(f.id)) throw FormatException('Duplicate festival id ${f.id}');
    }
    return FestivalCalendar(
      list,
      coverageYears: [for (final y in j['coverageYears'] as List) y as int],
      reviewedOn: DateTime.parse(j['reviewedOn'] as String),
    );
  }

  Festival? byId(String id) {
    for (final f in festivals) {
      if (f.id == id) return f;
    }
    return null;
  }

  List<Festival> get evergreen => [for (final f in festivals) if (f.isEvergreen) f];

  /// Occurrences that are in progress on [today] or start within [horizonDays], soonest first.
  List<FestivalOccurrence> upcoming(DateTime today, {int horizonDays = 120}) {
    final d0 = DateTime(today.year, today.month, today.day);
    final out = <FestivalOccurrence>[];
    for (final f in festivals) {
      for (final y in [d0.year - 1, d0.year, d0.year + 1]) {
        final s = f.startIn(y);
        if (s == null) continue;
        final occ = FestivalOccurrence(f, s, tentative: f.tentativeYears.contains(y));
        final dist = occ.daysFrom(d0);
        if (occ.isOn(d0) || (dist >= 0 && dist <= horizonDays)) out.add(occ);
      }
    }
    out.sort((a, b) {
      final c = a.start.compareTo(b.start);
      return c != 0 ? c : (b.festival.major ? 1 : 0) - (a.festival.major ? 1 : 0);
    });
    return out;
  }

  /// Festivals happening on [today] (major first).
  List<FestivalOccurrence> today(DateTime today) {
    final list = [for (final o in upcoming(today, horizonDays: 0)) if (o.isOn(today)) o];
    list.sort((a, b) => (b.festival.major ? 1 : 0) - (a.festival.major ? 1 : 0));
    return list;
  }

  /// Ranking for the Home hero and the Festival Wishes rail: today's festivals first, then festivals inside
  /// their promotion window ordered by a score that favours closeness and major festivals.
  List<FestivalOccurrence> prioritized(DateTime today) {
    final occ = [
      for (final o in upcoming(today, horizonDays: 45))
        if (o.isOn(today) || o.daysFrom(today) <= o.festival.lead) o,
    ];
    double score(FestivalOccurrence o) {
      if (o.isOn(today)) return 1000 + (o.festival.major ? 100 : 0);
      final d = o.daysFrom(today);
      return (o.festival.major ? 60 : 30) - d * 2.0;
    }

    occ.sort((a, b) => score(b).compareTo(score(a)));
    return occ;
  }

  /// Whether dates for [year] have been reviewed (drives an in-app "calendar needs update" hint).
  bool covers(int year) => coverageYears.contains(year);
}
