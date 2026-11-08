// lib/features/daily_discover/festival_wishes/wishes.dart
//
// Bundled festival wishes (assets/discover/wishes.json): English/Hindi pairs per festival.

import 'dart:convert';

import 'package:equatable/equatable.dart';

enum ContentLang {
  en('English'),
  hi('हिन्दी');

  const ContentLang(this.label);
  final String label;
}

enum WishKind { greeting, blessing, quote, short }

class BilingualText extends Equatable {
  const BilingualText(this.en, this.hi);
  final String en;
  final String hi;

  String of(ContentLang l) => l == ContentLang.en ? en : hi;

  @override
  List<Object?> get props => [en, hi];
}

class Wish extends Equatable {
  const Wish({required this.id, required this.festivalId, required this.kind, required this.text});

  /// Stable id: `<festival>#<index>` (used for favourites and recently viewed).
  final String id;
  final String festivalId;
  final WishKind kind;
  final BilingualText text;

  @override
  List<Object?> get props => [id];
}

class WishLibrary {
  WishLibrary(this.byFestival);

  final Map<String, List<Wish>> byFestival;

  factory WishLibrary.parse(String json) {
    final j = jsonDecode(json) as Map<String, dynamic>;
    final out = <String, List<Wish>>{};
    (j['wishes'] as Map<String, dynamic>).forEach((fid, list) {
      final items = list as List;
      out[fid] = [
        for (var i = 0; i < items.length; i++)
          Wish(
            id: '$fid#$i',
            festivalId: fid,
            kind: WishKind.values.byName((items[i] as Map)['k'] as String),
            text: BilingualText((items[i] as Map)['en'] as String, (items[i] as Map)['hi'] as String),
          ),
      ];
    });
    return WishLibrary(out);
  }

  List<Wish> forFestival(String id) => byFestival[id] ?? const [];

  Wish? byId(String id) {
    final fid = id.split('#').first;
    for (final w in forFestival(fid)) {
      if (w.id == id) return w;
    }
    return null;
  }
}
