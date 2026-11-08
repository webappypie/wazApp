// Festival calendar correctness, content coverage, template distinctness/legibility and daily rotation.
// Reads the real bundled assets from disk, so a bad edit to the JSON fails here before it ships.

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:wazapp/features/daily_discover/daily_quotes/daily_quotes.dart';
import 'package:wazapp/features/daily_discover/festival_calendar/festival_calendar.dart';
import 'package:wazapp/features/daily_discover/festival_wishes/wishes.dart';
import 'package:wazapp/features/daily_discover/status_templates/design_spec.dart';
import 'package:wazapp/features/daily_discover/status_templates/motifs.dart';
import 'package:wazapp/features/daily_discover/status_templates/template_catalog.dart';
import 'package:wazapp/features/editor/domain/edit_state.dart';
import 'package:wazapp/features/status_maker/domain/status_templates.dart' show containsDevanagari;

String asset(String name) => File('assets/discover/$name').readAsStringSync();

double _lum(Color c) {
  double ch(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  final cal = FestivalCalendar.parse(asset('festivals.json'));
  final wishes = WishLibrary.parse(asset('wishes.json'));
  final quotes = QuoteLibrary.parse(asset('quotes.json'));
  final catalog = TemplateCatalog.parse(asset('templates.json'));

  group('festival calendar', () {
    test('covers every festival the product requires', () {
      const required = [
        'diwali', 'holi', 'eid_al_fitr', 'eid_al_adha', 'ramadan', 'christmas', 'new_year', 'independence_day',
        'republic_day', 'raksha_bandhan', 'janmashtami', 'navratri', 'dussehra', 'ganesh_chaturthi', 'durga_puja',
        'pongal', 'onam', 'baisakhi', 'chhath_puja', 'guru_nanak_jayanti', 'buddha_purnima', 'makar_sankranti',
        'valentines_day', 'mothers_day', 'fathers_day', 'friendship_day', 'birthday', 'anniversary',
      ];
      for (final id in required) {
        expect(cal.byId(id), isNotNull, reason: id);
      }
      expect(cal.festivals.length, greaterThanOrEqualTo(40));
    });

    test('fixed and nth-weekday rules give the right dates', () {
      expect(cal.byId('christmas')!.startIn(2026), DateTime(2026, 12, 25));
      expect(cal.byId('independence_day')!.startIn(2031), DateTime(2031, 8, 15));
      // 2nd Sunday of May, 3rd Sunday of June, 1st Sunday of August.
      expect(cal.byId('mothers_day')!.startIn(2026), DateTime(2026, 5, 10));
      expect(cal.byId('mothers_day')!.startIn(2027), DateTime(2027, 5, 9));
      expect(cal.byId('fathers_day')!.startIn(2026), DateTime(2026, 6, 21));
      expect(cal.byId('fathers_day')!.startIn(2027), DateTime(2027, 6, 20));
      expect(cal.byId('friendship_day')!.startIn(2026), DateTime(2026, 8, 2));
      expect(cal.byId('friendship_day')!.startIn(2027), DateTime(2027, 8, 1));
      for (final y in [2026, 2027, 2028, 2030]) {
        expect(cal.byId('mothers_day')!.startIn(y)!.weekday, DateTime.sunday);
      }
    });

    test('lunar festivals use reviewed dates and never guess an unreviewed year', () {
      expect(cal.byId('diwali')!.startIn(2026), DateTime(2026, 11, 8));
      expect(cal.byId('diwali')!.startIn(2027), DateTime(2027, 10, 29));
      expect(cal.byId('holi')!.startIn(2026), DateTime(2026, 3, 4));
      expect(cal.byId('chhath_puja')!.startIn(2026), DateTime(2026, 11, 15));
      expect(cal.byId('guru_nanak_jayanti')!.startIn(2026), DateTime(2026, 11, 24));
      expect(cal.byId('eid_al_adha')!.startIn(2026), DateTime(2026, 5, 28));
      expect(cal.byId('diwali')!.startIn(2028), isNull, reason: '2028 not reviewed yet');
      expect(cal.byId('eid_al_fitr')!.tentativeYears, contains(2027));
    });

    test('every dated festival has a date in each covered year; evergreen ones never do', () {
      for (final f in cal.festivals) {
        for (final y in cal.coverageYears) {
          if (f.isEvergreen) {
            expect(f.startIn(y), isNull, reason: f.id);
          } else {
            expect(f.startIn(y), isNotNull, reason: '${f.id} $y');
            expect(f.startIn(y)!.year, y, reason: f.id);
          }
        }
      }
    });

    test('Diwali is the top priority on Diwali day 2026', () {
      final p = cal.prioritized(DateTime(2026, 11, 8, 9));
      expect(p.first.festival.id, 'diwali');
      expect(cal.today(DateTime(2026, 11, 8)).map((o) => o.festival.id), contains('diwali'));
    });

    test('the day after Diwali, the nearer major festival outranks a closer minor one', () {
      final p = cal.prioritized(DateTime(2026, 11, 9));
      // Chhath (major, 6 days) beats Govardhan Puja (minor, 1 day) and Bhai Dooj (minor, 2 days).
      expect(p.first.festival.id, 'chhath_puja');
      expect(p.map((o) => o.festival.id), containsAll(['govardhan_puja', 'bhai_dooj']));
      expect(p.map((o) => o.festival.id), isNot(contains('diwali')), reason: 'past festivals drop off');
    });

    test('promotion windows: Christmas leads in mid-December, nothing far away is promoted', () {
      expect(cal.prioritized(DateTime(2026, 12, 15)).first.festival.id, 'christmas');
      final march = cal.prioritized(DateTime(2027, 2, 1));
      for (final o in march) {
        expect(o.daysFrom(DateTime(2027, 2, 1)), lessThanOrEqualTo(o.festival.lead));
      }
    });

    test('multi-day festivals are "on" throughout and across the year boundary upcoming works', () {
      final nav = cal.upcoming(DateTime(2026, 10, 15)).firstWhere((o) => o.festival.id == 'navratri');
      expect(nav.isOn(DateTime(2026, 10, 15)), isTrue);
      expect(nav.isOn(DateTime(2026, 10, 19)), isTrue);
      expect(nav.isOn(DateTime(2026, 10, 20)), isFalse);
      final ny = cal.upcoming(DateTime(2026, 12, 28), horizonDays: 10).map((o) => o.festival.id);
      expect(ny, contains('new_year'));
    });

    test('date changes: priority moves as the clock advances', () {
      final ids = [
        for (final d in [DateTime(2026, 8, 20), DateTime(2026, 9, 1), DateTime(2026, 9, 10), DateTime(2026, 10, 12)])
          cal.prioritized(d).first.festival.id,
      ];
      // 20 Aug: Onam (major, 26 Aug) narrowly outranks Raksha Bandhan (major, 28 Aug); both are promoted.
      expect(ids, ['onam', 'janmashtami', 'ganesh_chaturthi', 'navratri']);
      expect(cal.prioritized(DateTime(2026, 8, 20)).map((o) => o.festival.id), contains('raksha_bandhan'));
    });
  });

  group('festival wishes', () {
    test('every festival has at least 2 bilingual wishes; Hindi is Devanagari, English is not', () {
      for (final f in cal.festivals) {
        final list = wishes.forFestival(f.id);
        expect(list.length, greaterThanOrEqualTo(2), reason: f.id);
        for (final w in list) {
          expect(w.text.en.trim(), isNotEmpty);
          expect(containsDevanagari(w.text.hi), isTrue, reason: w.id);
          expect(containsDevanagari(w.text.en), isFalse, reason: w.id);
        }
        expect(containsDevanagari(f.greetHi), isTrue, reason: f.id);
      }
      expect(wishes.byFestival.keys.toSet().difference({for (final f in cal.festivals) f.id}), isEmpty,
          reason: 'no wishes for unknown festivals');
    });

    test('no duplicated wish text anywhere', () {
      final all = [for (final l in wishes.byFestival.values) for (final w in l) w.text.en];
      expect(all.toSet().length, all.length);
    });
  });

  group('templates', () {
    test('a substantial, distinct catalogue covering every festival and category', () {
      expect(catalog.all.length, greaterThanOrEqualTo(150));
      for (final f in cal.festivals) {
        expect(catalog.forGroup(f.id).length, greaterThanOrEqualTo(2), reason: f.id);
      }
      for (final c in quotes.categories) {
        expect(catalog.forGroup(c.id).length, greaterThanOrEqualTo(2), reason: c.id);
      }
      expect(catalog.forGroup('weather').length, greaterThanOrEqualTo(6));
      expect(catalog.forGroup('event').length, greaterThanOrEqualTo(3));
      final festivalDesigns = [for (final f in cal.festivals) ...catalog.forGroup(f.id)];
      expect(festivalDesigns.length, greaterThanOrEqualTo(120));
    });

    test('within a group, no two designs share motif + layout, and none is a pure recolour', () {
      // The catalogue constructor already rejects duplicates; also check no two designs anywhere are
      // identical apart from their id/name.
      final seen = <String>{};
      for (final s in catalog.all) {
        final key = [s.group, s.motif, s.layout, s.bg, s.bgColors, s.motifColors, s.headingFont].join('|');
        expect(seen.add(key), isTrue, reason: s.id);
      }
      expect(() => TemplateCatalog([catalog.all.first, catalog.all.first]), throwsFormatException);
    });

    test('names are unique within a group, fonts are bundled, and the motif is real', () {
      final fontKeys = kEditorFonts.map((f) => f.key).toSet();
      for (final g in catalog.groups) {
        final names = catalog.forGroup(g).map((s) => s.name).toList();
        expect(names.toSet().length, names.length, reason: g);
      }
      for (final s in catalog.all) {
        expect(fontKeys, containsAll([s.headingFont, s.bodyFont]), reason: s.id);
        expect(s.motif, isNot(MotifKind.none), reason: s.id);
        expect(s.bgColors, isNotEmpty, reason: s.id);
      }
    });

    test('text is legible: heading and body contrast >= 3:1 against the background or text panel', () {
      final failures = <String>[];
      for (final s in catalog.all) {
        final backs = s.layout == DesignLayout.bottomCard
            ? [Color.alphaBlend(s.panelColor ?? const Color(0x8C000000), s.bgColors.first)]
            : s.bgColors;
        for (final b in backs) {
          for (final (label, c) in [('heading', s.headingColor), ('body', s.bodyColor)]) {
            final r = contrast(c, b);
            if (r < 3.0) failures.add('${s.id} $label ${r.toStringAsFixed(2)}');
          }
        }
      }
      expect(failures, isEmpty);
    });
  });

  group('daily quotes and rotation', () {
    test('ten bilingual categories with enough content', () {
      expect(quotes.categories.map((c) => c.id), [
        'good_morning', 'good_night', 'motivation', 'love_friendship', 'life', 'attitude', 'funny', 'positive',
        'weekend', 'special_day',
      ]);
      for (final c in quotes.categories) {
        expect(c.items.length, greaterThanOrEqualTo(6), reason: c.id);
        for (final q in c.items) {
          expect(containsDevanagari(q.text.hi), isTrue, reason: q.id);
        }
      }
    });

    test('featured pick is stable within a day, changes across days, and advances per Home visit', () {
      final items = quotes.byId('motivation')!.items;
      final d = DateTime(2026, 11, 8, 9);
      expect(dailyPick(items, d, salt: 'motivation'), dailyPick(items, DateTime(2026, 11, 8, 22), salt: 'motivation'));
      final over10 = {for (var i = 0; i < 10; i++) dailyPick(items, d.add(Duration(days: i)), salt: 'motivation')};
      expect(over10.length, greaterThanOrEqualTo(5));
      expect(dailyPick(items, d, salt: 'motivation', visit: 1), isNot(dailyPick(items, d, salt: 'motivation')));
      final week = {for (var v = 0; v < items.length; v++) dailyPick(items, d, salt: 'motivation', visit: v)};
      expect(week.length, items.length, reason: 'visits cycle through every item before repeating');
    });

    test('weekend wishes never name a specific weekday (they are shown Fri–Sun)', () {
      for (final q in quotes.byId('weekend')!.items) {
        expect(q.text.en, isNot(matches(RegExp('Friday|Saturday|Sunday'))), reason: q.id);
        expect(q.text.hi, isNot(matches(RegExp('शुक्रवार|शनिवार|रविवार'))), reason: q.id);
      }
    });

    test('time-of-day category', () {
      expect(timelyCategory(DateTime(2026, 11, 9, 7)), 'good_morning');
      expect(timelyCategory(DateTime(2026, 11, 9, 23)), 'good_night');
      expect(timelyCategory(DateTime(2026, 11, 9, 15)), 'motivation'); // Monday
      expect(timelyCategory(DateTime(2026, 11, 8, 15)), 'weekend'); // Sunday
    });

    test('quote and wish ids round-trip', () {
      final q = quotes.byId('life')!.items[3];
      expect(quotes.quoteById(q.id), q);
      final w = wishes.forFestival('holi')[2];
      expect(wishes.byId(w.id), w);
      expect(ContentLang.hi.label, 'हिन्दी');
    });
  });

  test('hex colours parse with and without alpha', () {
    expect(parseHexColor('#FF0000'), const Color(0xFFFF0000));
    expect(parseHexColor('#80000000'), const Color(0x80000000));
    expect(() => parseHexColor('#123'), throwsFormatException);
  });
}
