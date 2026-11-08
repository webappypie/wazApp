// lib/features/daily_discover/status_templates/design_spec.dart
//
// A Daily Discover status design: background + motif + layout + typography. Specs are data (loaded from
// assets/discover/templates.json), so designs can be added or tuned without touching the renderer.

import 'dart:ui' show Color;

import 'package:equatable/equatable.dart';

import 'motifs.dart';

enum DesignBg { solid, linear, radial }

/// Where the motif and the text blocks go on the 9:16 canvas.
enum DesignLayout {
  /// Motif centred in the upper third, heading and message stacked below.
  centerStack,

  /// Large heading at the top, message in the middle, motif along the bottom.
  topHeading,

  /// Motif fills the top half, text sits on a rounded panel in the lower half.
  bottomCard,

  /// Thin double frame, small motif at the top, text centred.
  framed,

  /// Editorial left-aligned text with the motif in the lower right.
  leftAligned;

  static DesignLayout parse(String s) => DesignLayout.values.firstWhere((l) => l.name == s, orElse: () => centerStack);
}

class DesignSpec extends Equatable {
  const DesignSpec({
    required this.id,
    required this.name,
    required this.group,
    required this.bg,
    required this.bgColors,
    required this.motif,
    required this.motifColors,
    required this.layout,
    required this.headingFont,
    required this.bodyFont,
    required this.headingColor,
    required this.bodyColor,
    this.angle = 1.57,
    this.panelColor,
  });

  final String id;
  final String name;

  /// Festival id, quote category id, or a fixed group (`weather`, `event`).
  final String group;
  final DesignBg bg;
  final List<Color> bgColors;
  final double angle;
  final MotifKind motif;
  final List<Color> motifColors;
  final DesignLayout layout;
  final String headingFont;
  final String bodyFont;
  final Color headingColor;
  final Color bodyColor;

  /// Text panel colour for [DesignLayout.bottomCard] (defaults to translucent black).
  final Color? panelColor;

  /// What makes two designs visually different. Two specs with the same signature would look alike apart
  /// from colour, so the catalogue rejects them (see `TemplateCatalog`).
  String get visualSignature => '$group|${motif.name}|${layout.name}';

  factory DesignSpec.fromJson(Map<String, dynamic> j) {
    List<Color> colors(Object? v) => [for (final s in (v as List? ?? const [])) parseHexColor(s as String)];
    return DesignSpec(
      id: j['id'] as String,
      name: j['name'] as String,
      group: j['group'] as String,
      bg: DesignBg.values.firstWhere((b) => b.name == (j['bg'] ?? 'linear'), orElse: () => DesignBg.linear),
      bgColors: colors(j['bgColors']),
      angle: (j['angle'] as num?)?.toDouble() ?? 1.57,
      motif: MotifKind.parse(j['motif'] as String? ?? 'none'),
      motifColors: colors(j['motifColors']),
      layout: DesignLayout.parse(j['layout'] as String? ?? 'centerStack'),
      headingFont: j['headingFont'] as String? ?? 'rozha',
      bodyFont: j['bodyFont'] as String? ?? 'hind',
      headingColor: parseHexColor(j['headingColor'] as String? ?? '#FFFFFF'),
      bodyColor: parseHexColor(j['bodyColor'] as String? ?? '#FFFFFF'),
      panelColor: j['panelColor'] == null ? null : parseHexColor(j['panelColor'] as String),
    );
  }

  @override
  List<Object?> get props => [id];
}

/// `#RRGGBB` or `#AARRGGBB`.
Color parseHexColor(String s) {
  var h = s.replaceFirst('#', '');
  if (h.length == 6) h = 'FF$h';
  if (h.length != 8) throw FormatException('Bad colour "$s"');
  return Color(int.parse(h, radix: 16));
}

/// The words on a design. Only [heading] or [message] needs to be non-empty.
class DesignContent extends Equatable {
  const DesignContent({this.heading = '', this.message = '', this.signature = '', this.footer = ''});

  final String heading;
  final String message;

  /// "From …" line the user personalises.
  final String signature;

  /// Small print (data source attribution, event source, date). Never user-hidden for weather/events.
  final String footer;

  DesignContent copyWith({String? heading, String? message, String? signature, String? footer}) => DesignContent(
        heading: heading ?? this.heading,
        message: message ?? this.message,
        signature: signature ?? this.signature,
        footer: footer ?? this.footer,
      );

  bool get isEmpty => heading.trim().isEmpty && message.trim().isEmpty;

  @override
  List<Object?> get props => [heading, message, signature, footer];
}
