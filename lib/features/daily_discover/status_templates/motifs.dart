// lib/features/daily_discover/status_templates/motifs.dart
//
// Procedural illustrations for Daily Discover status designs, drawn with dart:ui (no image assets, no
// network, no licensing questions). Every motif paints into the rect the layout gives it; "scatter"
// motifs (fireworks, confetti, snow, ...) decorate the whole canvas behind the text instead.
// Religious figures are deliberately not drawn: festivals are represented by lamps, lights, flowers,
// kites, moons and other widely used decorative symbols.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

enum MotifKind {
  none,
  diya,
  diyaRow,
  rangoli,
  fireworks,
  lanterns,
  crescent,
  domes,
  colorSplash,
  tricolor,
  chakra,
  kites,
  sunrise,
  claypot,
  rakhi,
  peacockFeather,
  dandiya,
  bowArrow,
  lotus,
  marigoldToran,
  snowflakes,
  xmasTree,
  confetti,
  balloons,
  bigHeart,
  heartsRain,
  rings,
  wheat,
  pookalam,
  fullMoon,
  bodhiLeaf,
  sunWater,
  flowerBloom,
  starBadge,
  friendshipBand,
  clouds,
  rain,
  sunRays,
  cake,
  teaCup,
  starryNight,
  mountains,
  musicNotes,
  mapPin,
  bells,
  petals,
  waves,
  sparkles;

  static MotifKind parse(String s) => MotifKind.values.firstWhere((m) => m.name == s, orElse: () => MotifKind.none);

  /// Motifs that decorate the whole canvas rather than a placed rect.
  bool get isScatter => const {
        MotifKind.fireworks,
        MotifKind.confetti,
        MotifKind.snowflakes,
        MotifKind.heartsRain,
        MotifKind.colorSplash,
        MotifKind.rain,
        MotifKind.starryNight,
        MotifKind.petals,
        MotifKind.sparkles,
      }.contains(this);
}

/// Paints [motif] into [area] using [colors] (at least one colour; missing ones derive from the first).
/// [canvasSize] is the full canvas (scatter motifs use it). [seed] keeps random scatter stable per design.
void paintMotif(ui.Canvas c, MotifKind motif, Rect area, Size canvasSize, List<Color> colors, int seed) {
  final p = _Palette(colors);
  final full = Offset.zero & canvasSize;
  final rnd = math.Random(seed);
  switch (motif) {
    case MotifKind.none:
      return;
    case MotifKind.diya:
      _diya(c, area.center.translate(0, area.height * 0.15), area.shortestSide * 0.42, p);
    case MotifKind.diyaRow:
      const n = 5;
      final s = area.width / n;
      for (var i = 0; i < n; i++) {
        final lift = (i - 2).abs() * s * 0.12;
        // Base sits high enough that the bowl (which extends ~0.4 r below it) is never clipped.
        _diya(c, Offset(area.left + s * (i + 0.5), area.bottom - s * 0.62 + lift), s * 0.42, p);
      }
    case MotifKind.rangoli:
      _rangoli(c, area.center, area.shortestSide * 0.48, p, petals: 12);
    case MotifKind.pookalam:
      _pookalam(c, area.center, area.shortestSide * 0.48, p);
    case MotifKind.fireworks:
      for (var i = 0; i < 7; i++) {
        final center = Offset(full.width * (0.1 + rnd.nextDouble() * 0.8), full.height * (0.05 + rnd.nextDouble() * 0.4));
        _burst(c, center, full.width * (0.08 + rnd.nextDouble() * 0.1), p.at(i), rays: 14 + rnd.nextInt(8));
      }
    case MotifKind.lanterns:
      for (var i = 0; i < 4; i++) {
        final x = area.left + area.width * (0.14 + i * 0.24);
        final len = area.height * (0.25 + (i.isEven ? 0.2 : 0.05));
        _lantern(c, Offset(x, area.top), len, area.width * 0.09, p.at(i));
      }
    case MotifKind.crescent:
      _crescent(c, area.center, area.shortestSide * 0.4, p.a);
      _star(c, area.center.translate(area.shortestSide * 0.2, -area.shortestSide * 0.14), area.shortestSide * 0.08,
          Paint()..color = p.b);
    case MotifKind.domes:
      _domes(c, area, p);
    case MotifKind.colorSplash:
      for (var i = 0; i < 14; i++) {
        final center = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height);
        _splash(c, center, full.width * (0.06 + rnd.nextDouble() * 0.12), p.at(i).withValues(alpha: 0.75), rnd);
      }
    case MotifKind.tricolor:
      _tricolor(c, area);
    case MotifKind.chakra:
      _chakra(c, area.center, area.shortestSide * 0.42, p.a);
    case MotifKind.kites:
      _kite(c, Offset(area.left + area.width * 0.3, area.top + area.height * 0.35), area.shortestSide * 0.26, p.a, p.b, -0.3);
      _kite(c, Offset(area.left + area.width * 0.72, area.top + area.height * 0.25), area.shortestSide * 0.18, p.b, p.c, 0.25);
      _kite(c, Offset(area.left + area.width * 0.6, area.top + area.height * 0.7), area.shortestSide * 0.13, p.c, p.a, 0.1);
    case MotifKind.sunrise:
      _sunrise(c, area, p);
    case MotifKind.claypot:
      _claypot(c, area, p);
    case MotifKind.rakhi:
      _rakhi(c, area, p);
    case MotifKind.peacockFeather:
      _feather(c, area, p);
    case MotifKind.dandiya:
      _dandiya(c, area, p);
    case MotifKind.bowArrow:
      _bowArrow(c, area, p);
    case MotifKind.lotus:
      _lotus(c, area.center.translate(0, area.height * 0.1), area.shortestSide * 0.45, p);
    case MotifKind.marigoldToran:
      _toran(c, area, p);
    case MotifKind.snowflakes:
      for (var i = 0; i < 26; i++) {
        _snowflake(c, Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height),
            full.width * (0.015 + rnd.nextDouble() * 0.03), p.a.withValues(alpha: 0.35 + rnd.nextDouble() * 0.5));
      }
    case MotifKind.xmasTree:
      _tree(c, area, p);
    case MotifKind.confetti:
      for (var i = 0; i < 70; i++) {
        final paint = Paint()..color = p.at(i).withValues(alpha: 0.85);
        final o = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height);
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(rnd.nextDouble() * math.pi);
        final s = full.width * (0.008 + rnd.nextDouble() * 0.012);
        if (i % 3 == 0) {
          c.drawCircle(Offset.zero, s, paint);
        } else {
          c.drawRect(Rect.fromCenter(center: Offset.zero, width: s * 2.4, height: s), paint);
        }
        c.restore();
      }
    case MotifKind.balloons:
      for (var i = 0; i < 4; i++) {
        final x = area.left + area.width * (0.18 + i * 0.22);
        final y = area.top + area.height * (0.3 + (i.isOdd ? 0.12 : 0));
        _balloon(c, Offset(x, y), area.width * 0.1, area.bottom, p.at(i));
      }
    case MotifKind.bigHeart:
      _heart(c, area.center, area.shortestSide * 0.32, Paint()..color = p.a);
      _heart(c, area.center, area.shortestSide * 0.4,
          Paint()
            ..color = p.b
            ..style = PaintingStyle.stroke
            ..strokeWidth = area.shortestSide * 0.02);
    case MotifKind.heartsRain:
      for (var i = 0; i < 26; i++) {
        _heart(c, Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height),
            full.width * (0.02 + rnd.nextDouble() * 0.035), Paint()..color = p.at(i).withValues(alpha: 0.5));
      }
    case MotifKind.rings:
      final r = area.shortestSide * 0.24;
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.16;
      c.drawCircle(area.center.translate(-r * 0.55, 0), r, ring..color = p.a);
      c.drawCircle(area.center.translate(r * 0.55, 0), r, ring..color = p.b);
      _diamond(c, area.center.translate(-r * 0.55, -r * 1.05), r * 0.28, p.c);
    case MotifKind.wheat:
      for (var i = 0; i < 5; i++) {
        _wheatStalk(c, Offset(area.center.dx + (i - 2) * area.width * 0.09, area.bottom), area.height * 0.85,
            (i - 2) * 0.12, p.at(i % 2));
      }
    case MotifKind.fullMoon:
      final r = area.shortestSide * 0.36;
      c.drawCircle(area.center, r * 1.35, Paint()..color = p.a.withValues(alpha: 0.18));
      c.drawCircle(area.center, r, Paint()..color = p.a);
      final crater = Paint()..color = p.b.withValues(alpha: 0.25);
      c.drawCircle(area.center.translate(-r * 0.3, -r * 0.2), r * 0.16, crater);
      c.drawCircle(area.center.translate(r * 0.25, r * 0.3), r * 0.11, crater);
      c.drawCircle(area.center.translate(r * 0.35, -r * 0.35), r * 0.07, crater);
    case MotifKind.bodhiLeaf:
      _leaf(c, area.center, area.shortestSide * 0.45, p);
    case MotifKind.sunWater:
      _sunWater(c, area, p);
    case MotifKind.flowerBloom:
      _flower(c, area.center, area.shortestSide * 0.3, p.a, p.b, 8);
      _flower(c, area.center.translate(-area.width * 0.28, area.height * 0.22), area.shortestSide * 0.16, p.b, p.c, 6);
      _flower(c, area.center.translate(area.width * 0.3, area.height * 0.2), area.shortestSide * 0.13, p.c, p.a, 6);
    case MotifKind.starBadge:
      final r = area.shortestSide * 0.38;
      _star(c, area.center, r, Paint()..color = p.a, points: 8, inner: 0.78);
      c.drawCircle(area.center, r * 0.62, Paint()..color = p.b);
      _star(c, area.center, r * 0.32, Paint()..color = p.a);
    case MotifKind.friendshipBand:
      _band(c, area, p);
    case MotifKind.clouds:
      _cloud(c, area.center.translate(-area.width * 0.12, 0), area.width * 0.34, p.a);
      _cloud(c, area.center.translate(area.width * 0.2, area.height * 0.18), area.width * 0.22, p.b);
    case MotifKind.rain:
      final paint = Paint()
        ..color = p.a.withValues(alpha: 0.45)
        ..strokeWidth = full.width * 0.006
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 80; i++) {
        final o = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height);
        c.drawLine(o, o.translate(-full.width * 0.012, full.width * 0.05), paint);
      }
    case MotifKind.sunRays:
      final r = area.shortestSide * 0.24;
      final ray = Paint()
        ..color = p.b
        ..strokeWidth = r * 0.12
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        c.drawLine(area.center + Offset(math.cos(a), math.sin(a)) * r * 1.3,
            area.center + Offset(math.cos(a), math.sin(a)) * r * 1.75, ray);
      }
      c.drawCircle(area.center, r, Paint()..color = p.a);
    case MotifKind.cake:
      _cake(c, area, p);
    case MotifKind.teaCup:
      _teaCup(c, area, p);
    case MotifKind.starryNight:
      for (var i = 0; i < 60; i++) {
        final o = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height * 0.7);
        final s = full.width * (0.002 + rnd.nextDouble() * 0.006);
        if (i % 9 == 0) {
          _star(c, o, s * 3, Paint()..color = p.a.withValues(alpha: 0.9), points: 4, inner: 0.3);
        } else {
          c.drawCircle(o, s, Paint()..color = p.a.withValues(alpha: 0.3 + rnd.nextDouble() * 0.6));
        }
      }
    case MotifKind.mountains:
      _mountains(c, area, p);
    case MotifKind.musicNotes:
      _note(c, area.center.translate(-area.width * 0.18, 0), area.shortestSide * 0.22, p.a, double: true);
      _note(c, area.center.translate(area.width * 0.2, -area.height * 0.15), area.shortestSide * 0.16, p.b);
    case MotifKind.mapPin:
      _pin(c, area.center, area.shortestSide * 0.3, p);
    case MotifKind.bells:
      _bell(c, area.center.translate(-area.width * 0.12, 0), area.shortestSide * 0.22, p.a, -0.2);
      _bell(c, area.center.translate(area.width * 0.12, area.height * 0.05), area.shortestSide * 0.18, p.b, 0.25);
      c.drawCircle(area.center.translate(0, -area.shortestSide * 0.32), area.shortestSide * 0.05, Paint()..color = p.c);
    case MotifKind.petals:
      for (var i = 0; i < 34; i++) {
        final o = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height);
        c.save();
        c.translate(o.dx, o.dy);
        c.rotate(rnd.nextDouble() * math.pi * 2);
        final s = full.width * (0.015 + rnd.nextDouble() * 0.02);
        c.drawOval(Rect.fromCenter(center: Offset.zero, width: s * 2.2, height: s), Paint()..color = p.at(i).withValues(alpha: 0.6));
        c.restore();
      }
    case MotifKind.waves:
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = area.height * 0.03
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final y0 = area.top + area.height * (0.3 + i * 0.18);
        final path = Path()..moveTo(area.left, y0);
        for (var x = 0.0; x <= area.width; x += area.width / 60) {
          path.lineTo(area.left + x, y0 + math.sin(x / area.width * math.pi * 4 + i) * area.height * 0.05);
        }
        c.drawPath(path, paint..color = p.at(i).withValues(alpha: 0.7));
      }
    case MotifKind.sparkles:
      for (var i = 0; i < 22; i++) {
        final o = Offset(rnd.nextDouble() * full.width, rnd.nextDouble() * full.height);
        _star(c, o, full.width * (0.01 + rnd.nextDouble() * 0.025), Paint()..color = p.at(i).withValues(alpha: 0.75),
            points: 4, inner: 0.25);
      }
  }
}

class _Palette {
  _Palette(List<Color> colors)
      : _c = colors.isEmpty ? const [Color(0xFFFFC107)] : colors;
  final List<Color> _c;
  Color get a => _c[0];
  Color get b => _c.length > 1 ? _c[1] : Color.lerp(_c[0], const Color(0xFFFFFFFF), 0.4)!;
  Color get c => _c.length > 2 ? _c[2] : Color.lerp(_c[0], const Color(0xFF000000), 0.3)!;
  Color at(int i) => _c[i % _c.length];
}

// --- Shapes -------------------------------------------------------------------------------------

void _star(ui.Canvas c, Offset center, double r, Paint paint, {int points = 5, double inner = 0.45}) {
  final path = Path();
  for (var i = 0; i < points * 2; i++) {
    final rr = i.isEven ? r : r * inner;
    final a = -math.pi / 2 + i * math.pi / points;
    final o = center + Offset(math.cos(a), math.sin(a)) * rr;
    i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
  }
  c.drawPath(path..close(), paint);
}

void _heart(ui.Canvas c, Offset center, double r, Paint paint) {
  final path = Path()
    ..moveTo(center.dx, center.dy + r)
    ..cubicTo(center.dx - r * 2, center.dy - r * 0.2, center.dx - r * 0.9, center.dy - r * 1.4, center.dx, center.dy - r * 0.4)
    ..cubicTo(center.dx + r * 0.9, center.dy - r * 1.4, center.dx + r * 2, center.dy - r * 0.2, center.dx, center.dy + r)
    ..close();
  c.drawPath(path, paint);
}

void _diya(ui.Canvas c, Offset base, double r, _Palette p) {
  // Glow, flame, then the clay bowl.
  c.drawCircle(base.translate(0, -r * 0.9), r * 0.9, Paint()..color = p.a.withValues(alpha: 0.18));
  final flame = Path()
    ..moveTo(base.dx, base.dy - r * 1.55)
    ..quadraticBezierTo(base.dx + r * 0.32, base.dy - r * 0.8, base.dx, base.dy - r * 0.45)
    ..quadraticBezierTo(base.dx - r * 0.32, base.dy - r * 0.8, base.dx, base.dy - r * 1.55);
  c.drawPath(flame, Paint()..color = p.a);
  c.drawOval(Rect.fromCenter(center: base.translate(0, -r * 0.72), width: r * 0.16, height: r * 0.4),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.75));
  final bowl = Path()
    ..moveTo(base.dx - r, base.dy - r * 0.35)
    ..quadraticBezierTo(base.dx, base.dy + r * 0.75, base.dx + r, base.dy - r * 0.35)
    ..quadraticBezierTo(base.dx + r * 0.55, base.dy - r * 0.15, base.dx, base.dy - r * 0.2)
    ..quadraticBezierTo(base.dx - r * 0.55, base.dy - r * 0.15, base.dx - r, base.dy - r * 0.35);
  c.drawPath(bowl, Paint()..color = p.c);
  c.drawPath(
      bowl,
      Paint()
        ..color = p.b
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06);
  for (var i = -2; i <= 2; i++) {
    c.drawCircle(base.translate(i * r * 0.3, r * 0.05), r * 0.05, Paint()..color = p.b);
  }
}

void _rangoli(ui.Canvas c, Offset o, double r, _Palette p, {required int petals}) {
  for (var ring = 0; ring < 3; ring++) {
    final rr = r * (1 - ring * 0.3);
    final paint = Paint()..color = p.at(ring);
    for (var i = 0; i < petals; i++) {
      final a = i * math.pi * 2 / petals + ring * math.pi / petals;
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(a);
      final petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(rr * 0.28, -rr * 0.55, 0, -rr)
        ..quadraticBezierTo(-rr * 0.28, -rr * 0.55, 0, 0);
      c.drawPath(petal, paint);
      c.restore();
    }
  }
  c.drawCircle(o, r * 0.18, Paint()..color = p.b);
  final dots = Paint()..color = p.a;
  for (var i = 0; i < petals * 2; i++) {
    final a = i * math.pi / petals;
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 1.1, r * 0.035, dots);
  }
}

void _pookalam(ui.Canvas c, Offset o, double r, _Palette p) {
  const rings = 5;
  for (var i = 0; i < rings; i++) {
    final rr = r * (1 - i / rings);
    final segs = 8 + i * 4;
    for (var s = 0; s < segs; s++) {
      final paint = Paint()..color = p.at(i + s % 2);
      c.drawArc(Rect.fromCircle(center: o, radius: rr), s * math.pi * 2 / segs, math.pi * 2 / segs, true, paint);
    }
  }
  c.drawCircle(o, r * 0.12, Paint()..color = const Color(0xFFFFFFFF));
}

void _burst(ui.Canvas c, Offset o, double r, Color color, {required int rays}) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = r * 0.04
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < rays; i++) {
    final a = i * math.pi * 2 / rays;
    final d = Offset(math.cos(a), math.sin(a));
    c.drawLine(o + d * r * 0.25, o + d * r, paint);
    c.drawCircle(o + d * r * 1.12, r * 0.04, paint);
  }
}

void _lantern(ui.Canvas c, Offset top, double cord, double w, Color color) {
  c.drawLine(top, top.translate(0, cord), Paint()
    ..color = color.withValues(alpha: 0.7)
    ..strokeWidth = w * 0.06);
  final body = Rect.fromCenter(center: top.translate(0, cord + w * 0.9), width: w * 1.3, height: w * 1.7);
  c.drawCircle(body.center, w * 1.2, Paint()..color = color.withValues(alpha: 0.2));
  c.drawRRect(RRect.fromRectAndRadius(body, Radius.circular(w * 0.6)), Paint()..color = color);
  c.drawRect(Rect.fromCenter(center: body.topCenter, width: w * 0.8, height: w * 0.2), Paint()..color = const Color(0xFF3B2A12));
  c.drawRect(Rect.fromCenter(center: body.bottomCenter, width: w * 0.8, height: w * 0.2), Paint()..color = const Color(0xFF3B2A12));
  c.drawLine(body.bottomCenter, body.bottomCenter.translate(0, w * 0.6), Paint()
    ..color = color
    ..strokeWidth = w * 0.08);
}

void _crescent(ui.Canvas c, Offset o, double r, Color color) {
  final outer = Path()..addOval(Rect.fromCircle(center: o, radius: r));
  final inner = Path()..addOval(Rect.fromCircle(center: o.translate(r * 0.42, -r * 0.18), radius: r * 0.88));
  c.drawPath(Path.combine(PathOperation.difference, outer, inner), Paint()..color = color);
}

void _domes(ui.Canvas c, Rect a, _Palette p) {
  final paint = Paint()..color = p.c;
  final baseY = a.bottom;
  final w = a.width;
  // Central dome on a base, two minarets, two small domes.
  c.drawRect(Rect.fromLTWH(a.left + w * 0.25, baseY - a.height * 0.35, w * 0.5, a.height * 0.35), paint);
  final dome = Path()
    ..moveTo(a.left + w * 0.3, baseY - a.height * 0.35)
    ..quadraticBezierTo(a.left + w * 0.3, baseY - a.height * 0.8, a.left + w * 0.5, baseY - a.height * 0.9)
    ..quadraticBezierTo(a.left + w * 0.7, baseY - a.height * 0.8, a.left + w * 0.7, baseY - a.height * 0.35)
    ..close();
  c.drawPath(dome, paint);
  for (final fx in [0.12, 0.88]) {
    c.drawRect(Rect.fromLTWH(a.left + w * (fx - 0.03), baseY - a.height * 0.85, w * 0.06, a.height * 0.85), paint);
    c.drawCircle(Offset(a.left + w * fx, baseY - a.height * 0.87), w * 0.04, paint);
  }
  _crescent(c, Offset(a.left + w * 0.5, baseY - a.height * 0.98), w * 0.035, p.a);
  final window = Paint()..color = p.a.withValues(alpha: 0.85);
  for (final fx in [0.38, 0.5, 0.62]) {
    c.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(a.left + w * (fx - 0.025), baseY - a.height * 0.25, w * 0.05, a.height * 0.15),
            topLeft: Radius.circular(w * 0.025), topRight: Radius.circular(w * 0.025)),
        window);
  }
}

void _splash(ui.Canvas c, Offset o, double r, Color color, math.Random rnd) {
  final paint = Paint()..color = color;
  c.drawCircle(o, r, paint);
  for (var i = 0; i < 7; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final d = r * (1.1 + rnd.nextDouble() * 0.7);
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * d, r * (0.08 + rnd.nextDouble() * 0.18), paint);
  }
}

void _tricolor(ui.Canvas c, Rect a) {
  const colors = [Color(0xFFFF9933), Color(0xFFFFFFFF), Color(0xFF138808)];
  final bandH = a.height / 3;
  for (var i = 0; i < 3; i++) {
    final path = Path()..moveTo(a.left, a.top + i * bandH);
    for (var x = 0.0; x <= a.width; x += a.width / 40) {
      path.lineTo(a.left + x, a.top + i * bandH + math.sin(x / a.width * math.pi * 2) * bandH * 0.18);
    }
    for (var x = a.width; x >= 0; x -= a.width / 40) {
      path.lineTo(a.left + x, a.top + (i + 1) * bandH + math.sin(x / a.width * math.pi * 2) * bandH * 0.18);
    }
    c.drawPath(path..close(), Paint()..color = colors[i]);
  }
  _chakra(c, a.center, bandH * 0.42, const Color(0xFF000080));
}

void _chakra(ui.Canvas c, Offset o, double r, Color color) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.08;
  c.drawCircle(o, r, paint);
  paint.strokeWidth = r * 0.03;
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    c.drawLine(o, o + Offset(math.cos(a), math.sin(a)) * r, paint);
  }
  c.drawCircle(o, r * 0.14, Paint()..color = color);
}

void _kite(ui.Canvas c, Offset o, double s, Color a, Color b, double tilt) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(tilt);
  final kite = Path()
    ..moveTo(0, -s)
    ..lineTo(s * 0.75, 0)
    ..lineTo(0, s * 1.1)
    ..lineTo(-s * 0.75, 0)
    ..close();
  c.drawPath(kite, Paint()..color = a);
  c.drawPath(Path()..moveTo(0, -s)..lineTo(s * 0.75, 0)..lineTo(0, 0)..close(), Paint()..color = b);
  final line = Paint()
    ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7)
    ..strokeWidth = s * 0.03
    ..style = PaintingStyle.stroke;
  final tail = Path()..moveTo(0, s * 1.1);
  for (var i = 1; i <= 6; i++) {
    tail.quadraticBezierTo(i.isOdd ? s * 0.3 : -s * 0.3, s * 1.1 + i * s * 0.2 - s * 0.1, 0, s * 1.1 + i * s * 0.2);
  }
  c.drawPath(tail, line);
  c.restore();
}

void _sunrise(ui.Canvas c, Rect a, _Palette p) {
  final o = Offset(a.center.dx, a.bottom - a.height * 0.15);
  final r = a.width * 0.22;
  final ray = Paint()..color = p.b.withValues(alpha: 0.5);
  for (var i = 0; i < 9; i++) {
    final ang = math.pi + i * math.pi / 8;
    final path = Path()
      ..moveTo(o.dx, o.dy)
      ..lineTo(o.dx + math.cos(ang - 0.08) * a.width, o.dy + math.sin(ang - 0.08) * a.width)
      ..lineTo(o.dx + math.cos(ang + 0.08) * a.width, o.dy + math.sin(ang + 0.08) * a.width)
      ..close();
    c.save();
    c.clipRect(a);
    c.drawPath(path, ray);
    c.restore();
  }
  c.drawArc(Rect.fromCircle(center: o, radius: r), math.pi, math.pi, true, Paint()..color = p.a);
  c.drawRect(Rect.fromLTRB(a.left, o.dy, a.right, a.bottom), Paint()..color = p.c);
}

void _claypot(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center.translate(0, a.height * 0.12);
  final r = a.shortestSide * 0.34;
  // Overflowing foam, pot body, decorated band, sugarcane on either side.
  for (var i = -2; i <= 2; i++) {
    c.drawCircle(o.translate(i * r * 0.28, -r * 1.02 - (2 - i.abs()) * r * 0.06), r * 0.22, Paint()..color = const Color(0xFFFFF8E1));
  }
  c.drawOval(Rect.fromCenter(center: o, width: r * 2.1, height: r * 1.9), Paint()..color = p.a);
  c.drawRect(Rect.fromCenter(center: o.translate(0, -r * 0.9), width: r * 1.1, height: r * 0.3), Paint()..color = p.a);
  c.drawRect(Rect.fromCenter(center: o.translate(0, -r * 0.1), width: r * 2.05, height: r * 0.22), Paint()..color = p.b);
  for (var i = -3; i <= 3; i++) {
    c.drawCircle(o.translate(i * r * 0.26, -r * 0.1), r * 0.05, Paint()..color = p.c);
  }
  final cane = Paint()
    ..color = const Color(0xFF6A8F2A)
    ..strokeWidth = r * 0.1
    ..strokeCap = StrokeCap.round;
  c.drawLine(o.translate(-r * 1.4, r * 0.9), o.translate(-r * 0.9, -r * 1.6), cane);
  c.drawLine(o.translate(r * 1.4, r * 0.9), o.translate(r * 0.9, -r * 1.6), cane);
}

void _rakhi(ui.Canvas c, Rect a, _Palette p) {
  final y = a.center.dy;
  final thread = Paint()
    ..color = p.b
    ..strokeWidth = a.height * 0.035
    ..style = PaintingStyle.stroke;
  final path = Path()
    ..moveTo(a.left, y + a.height * 0.1)
    ..quadraticBezierTo(a.center.dx, y - a.height * 0.15, a.right, y + a.height * 0.1);
  c.drawPath(path, thread);
  final o = a.center.translate(0, -a.height * 0.02);
  final r = a.shortestSide * 0.3;
  _flower(c, o, r, p.a, p.c, 10);
  c.drawCircle(o, r * 0.42, Paint()..color = p.b);
  _star(c, o, r * 0.3, Paint()..color = p.a, points: 6);
}

void _feather(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center;
  final h = a.height * 0.8;
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(0.35);
  final vane = Paint()..color = p.c;
  for (var i = 0; i < 18; i++) {
    final y = -h * 0.45 + i * h * 0.04;
    final wv = h * 0.2 * math.sin((i + 2) / 20 * math.pi);
    c.drawLine(Offset(0, y), Offset(-wv, y - h * 0.05), vane..strokeWidth = h * 0.012);
    c.drawLine(Offset(0, y), Offset(wv, y - h * 0.05), vane);
  }
  c.drawLine(Offset(0, -h * 0.5), Offset(0, h * 0.5), Paint()
    ..color = p.b
    ..strokeWidth = h * 0.015);
  final eye = Offset(0, -h * 0.28);
  c.drawOval(Rect.fromCenter(center: eye, width: h * 0.26, height: h * 0.32), Paint()..color = p.b);
  c.drawOval(Rect.fromCenter(center: eye, width: h * 0.17, height: h * 0.22), Paint()..color = p.a);
  c.drawOval(Rect.fromCenter(center: eye.translate(0, h * 0.01), width: h * 0.08, height: h * 0.11), Paint()..color = const Color(0xFF0B2A6F));
  c.restore();
}

void _dandiya(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center;
  final len = a.shortestSide * 0.9;
  for (final (ang, col) in [(0.75, p.a), (-0.75, p.b)]) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ang);
    final rect = Rect.fromCenter(center: Offset.zero, width: len * 0.07, height: len);
    c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(len * 0.035)), Paint()..color = col);
    for (var i = -3; i <= 3; i++) {
      c.drawRect(Rect.fromCenter(center: Offset(0, i * len * 0.12), width: len * 0.07, height: len * 0.025), Paint()..color = p.c);
    }
    c.drawCircle(Offset(0, -len * 0.52), len * 0.045, Paint()..color = p.c);
    c.drawCircle(Offset(0, len * 0.52), len * 0.045, Paint()..color = p.c);
    c.restore();
  }
}

void _bowArrow(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center;
  final r = a.shortestSide * 0.42;
  final bow = Paint()
    ..color = p.a
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.07
    ..strokeCap = StrokeCap.round;
  c.drawArc(Rect.fromCircle(center: o.translate(-r * 0.4, 0), radius: r), -math.pi / 2.6, math.pi / 1.3, false, bow);
  final top = o.translate(-r * 0.4, 0) + Offset(math.cos(-math.pi / 2.6), math.sin(-math.pi / 2.6)) * r;
  final bottom = o.translate(-r * 0.4, 0) + Offset(math.cos(math.pi / 2.6), math.sin(math.pi / 2.6)) * r;
  c.drawLine(top, bottom, Paint()
    ..color = p.b
    ..strokeWidth = r * 0.02);
  final shaft = Paint()
    ..color = p.b
    ..strokeWidth = r * 0.045;
  c.drawLine(o.translate(-r * 0.7, 0), o.translate(r * 1.0, 0), shaft);
  c.drawPath(
      Path()
        ..moveTo(o.dx + r * 1.15, o.dy)
        ..lineTo(o.dx + r * 0.92, o.dy - r * 0.1)
        ..lineTo(o.dx + r * 0.92, o.dy + r * 0.1)
        ..close(),
      Paint()..color = p.c);
}

void _lotus(ui.Canvas c, Offset o, double r, _Palette p) {
  void petal(double ang, double len, double wid, Color col) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(ang);
    c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(wid, -len * 0.5, 0, -len)
          ..quadraticBezierTo(-wid, -len * 0.5, 0, 0),
        Paint()..color = col);
    c.restore();
  }

  for (final a in [-1.25, 1.25]) {
    petal(a, r * 0.8, r * 0.32, p.c);
  }
  for (final a in [-0.75, 0.75]) {
    petal(a, r * 0.95, r * 0.34, p.b);
  }
  for (final a in [-0.32, 0.32]) {
    petal(a, r * 1.05, r * 0.34, p.a);
  }
  petal(0, r * 1.15, r * 0.34, Color.lerp(p.a, const Color(0xFFFFFFFF), 0.25)!);
  c.drawOval(Rect.fromCenter(center: o.translate(0, r * 0.08), width: r * 1.6, height: r * 0.22), Paint()..color = p.c.withValues(alpha: 0.6));
}

void _toran(ui.Canvas c, Rect a, _Palette p) {
  // Marigold strings swagging across the top, with hanging strands and leaves.
  final top = a.top + a.height * 0.08;
  final sag = a.height * 0.22;
  final r = a.width * 0.022;
  for (var i = 0; i <= 28; i++) {
    final t = i / 28;
    final x = a.left + t * a.width;
    final y = top + math.sin(t * math.pi * 3).abs() * sag;
    c.drawCircle(Offset(x, y), r, Paint()..color = p.at(i));
  }
  for (var k = 0; k <= 6; k++) {
    final x = a.left + k * a.width / 6;
    for (var j = 0; j < 6; j++) {
      c.drawCircle(Offset(x, top + j * r * 1.9), r * 0.9, Paint()..color = p.at(j + k));
    }
    final leafPath = Path()
      ..moveTo(x, top + 6 * r * 1.9)
      ..quadraticBezierTo(x + r * 1.2, top + 7.2 * r * 1.9, x, top + 8.4 * r * 1.9)
      ..quadraticBezierTo(x - r * 1.2, top + 7.2 * r * 1.9, x, top + 6 * r * 1.9);
    c.drawPath(leafPath, Paint()..color = const Color(0xFF2E7D32));
  }
}

void _snowflake(ui.Canvas c, Offset o, double r, Color color) {
  final paint = Paint()
    ..color = color
    ..strokeWidth = r * 0.14
    ..strokeCap = StrokeCap.round;
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    final d = Offset(math.cos(a), math.sin(a));
    c.drawLine(o, o + d * r, paint);
    final m = o + d * r * 0.55;
    final n1 = Offset(math.cos(a + 0.7), math.sin(a + 0.7));
    final n2 = Offset(math.cos(a - 0.7), math.sin(a - 0.7));
    c.drawLine(m, m + n1 * r * 0.3, paint);
    c.drawLine(m, m + n2 * r * 0.3, paint);
  }
}

void _tree(ui.Canvas c, Rect a, _Palette p) {
  final cx = a.center.dx;
  final h = a.height * 0.85;
  final top = a.top + a.height * 0.08;
  for (var i = 0; i < 3; i++) {
    final y0 = top + i * h * 0.22;
    final half = h * (0.18 + i * 0.09);
    c.drawPath(
        Path()
          ..moveTo(cx, y0)
          ..lineTo(cx + half, y0 + h * 0.36)
          ..lineTo(cx - half, y0 + h * 0.36)
          ..close(),
        Paint()..color = p.a);
  }
  c.drawRect(Rect.fromCenter(center: Offset(cx, top + h * 0.88), width: h * 0.1, height: h * 0.14), Paint()..color = const Color(0xFF6D4C41));
  _star(c, Offset(cx, top), h * 0.07, Paint()..color = p.b);
  final rnd = math.Random(7);
  for (var i = 0; i < 12; i++) {
    final y = top + h * (0.15 + rnd.nextDouble() * 0.6);
    final spread = (y - top) / h * h * 0.42;
    c.drawCircle(Offset(cx + (rnd.nextDouble() * 2 - 1) * spread * 0.8, y), h * 0.022, Paint()..color = i.isEven ? p.b : p.c);
  }
}

void _balloon(ui.Canvas c, Offset o, double r, double stringEnd, Color color) {
  c.drawLine(o.translate(0, r * 1.25), Offset(o.dx, stringEnd), Paint()
    ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6)
    ..strokeWidth = r * 0.04);
  c.drawOval(Rect.fromCenter(center: o, width: r * 2, height: r * 2.4), Paint()..color = color);
  c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + r * 1.2)
        ..lineTo(o.dx - r * 0.15, o.dy + r * 1.38)
        ..lineTo(o.dx + r * 0.15, o.dy + r * 1.38)
        ..close(),
      Paint()..color = color);
  c.drawOval(Rect.fromCenter(center: o.translate(-r * 0.4, -r * 0.5), width: r * 0.35, height: r * 0.6),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.35));
}

void _diamond(ui.Canvas c, Offset o, double r, Color color) {
  c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy - r)
        ..lineTo(o.dx + r, o.dy)
        ..lineTo(o.dx, o.dy + r * 1.3)
        ..lineTo(o.dx - r, o.dy)
        ..close(),
      Paint()..color = color);
}

void _wheatStalk(ui.Canvas c, Offset base, double h, double tilt, Color color) {
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(tilt);
  c.drawLine(Offset.zero, Offset(0, -h), Paint()
    ..color = color
    ..strokeWidth = h * 0.012);
  for (var i = 0; i < 7; i++) {
    final y = -h * 0.55 - i * h * 0.06;
    for (final s in [-1.0, 1.0]) {
      c.save();
      c.translate(0, y);
      c.rotate(s * 0.5);
      c.drawOval(Rect.fromCenter(center: Offset(0, -h * 0.03), width: h * 0.035, height: h * 0.075), Paint()..color = color);
      c.restore();
    }
  }
  c.restore();
}

void _leaf(ui.Canvas c, Offset o, double r, _Palette p) {
  final path = Path()
    ..moveTo(o.dx, o.dy + r)
    ..cubicTo(o.dx - r * 1.1, o.dy + r * 0.2, o.dx - r * 0.7, o.dy - r * 0.8, o.dx, o.dy - r * 1.1)
    ..cubicTo(o.dx + r * 0.7, o.dy - r * 0.8, o.dx + r * 1.1, o.dy + r * 0.2, o.dx, o.dy + r);
  c.drawPath(path, Paint()..color = p.a);
  final vein = Paint()
    ..color = p.b
    ..strokeWidth = r * 0.03
    ..style = PaintingStyle.stroke;
  c.drawLine(o.translate(0, r * 1.25), o.translate(0, -r * 1.0), vein);
  for (var i = 0; i < 5; i++) {
    final y = o.dy + r * 0.6 - i * r * 0.35;
    c.drawLine(Offset(o.dx, y), Offset(o.dx - r * 0.5, y - r * 0.25), vein);
    c.drawLine(Offset(o.dx, y), Offset(o.dx + r * 0.5, y - r * 0.25), vein);
  }
}

void _sunWater(ui.Canvas c, Rect a, _Palette p) {
  final horizon = a.top + a.height * 0.55;
  final o = Offset(a.center.dx, horizon);
  c.drawCircle(o, a.width * 0.2, Paint()..color = p.a);
  c.drawRect(Rect.fromLTRB(a.left, horizon, a.right, a.bottom), Paint()..color = p.c);
  final glint = Paint()..color = p.a.withValues(alpha: 0.7);
  for (var i = 0; i < 6; i++) {
    final w = a.width * (0.32 - i * 0.045);
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(o.dx, horizon + a.height * (0.05 + i * 0.06)), width: w, height: a.height * 0.018),
            Radius.circular(a.height * 0.01)),
        glint);
  }
}

void _flower(ui.Canvas c, Offset o, double r, Color petal, Color center, int n) {
  for (var i = 0; i < n; i++) {
    final a = i * math.pi * 2 / n;
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 0.6, r * 0.42, Paint()..color = petal);
  }
  c.drawCircle(o, r * 0.38, Paint()..color = center);
}

void _band(ui.Canvas c, Rect a, _Palette p) {
  final y = a.center.dy;
  for (var k = 0; k < 3; k++) {
    final path = Path()..moveTo(a.left, y);
    for (var x = 0.0; x <= a.width; x += a.width / 50) {
      path.lineTo(a.left + x, y + math.sin(x / a.width * math.pi * 6 + k * 2.1) * a.height * 0.08);
    }
    c.drawPath(
        path,
        Paint()
          ..color = p.at(k)
          ..style = PaintingStyle.stroke
          ..strokeWidth = a.height * 0.05
          ..strokeCap = StrokeCap.round);
  }
  for (var i = 1; i < 6; i++) {
    c.drawCircle(Offset(a.left + i * a.width / 6, y), a.height * 0.06, Paint()..color = p.at(i + 1));
  }
}

void _cloud(ui.Canvas c, Offset o, double w, Color color) {
  final paint = Paint()..color = color;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: w, height: w * 0.32), Radius.circular(w * 0.16)), paint);
  c.drawCircle(o.translate(-w * 0.15, -w * 0.12), w * 0.2, paint);
  c.drawCircle(o.translate(w * 0.12, -w * 0.16), w * 0.26, paint);
}

void _cake(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center.translate(0, a.height * 0.15);
  final w = a.shortestSide * 0.7;
  final tier1 = Rect.fromCenter(center: o, width: w, height: w * 0.32);
  final tier2 = Rect.fromCenter(center: o.translate(0, -w * 0.3), width: w * 0.7, height: w * 0.28);
  c.drawRRect(RRect.fromRectAndRadius(tier1, Radius.circular(w * 0.04)), Paint()..color = p.a);
  c.drawRRect(RRect.fromRectAndRadius(tier2, Radius.circular(w * 0.04)), Paint()..color = p.b);
  final drip = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.9);
  for (final t in [tier1, tier2]) {
    for (var i = 0; i < 6; i++) {
      c.drawCircle(Offset(t.left + t.width * (i + 0.5) / 6, t.top + t.height * 0.12), t.height * 0.16, drip);
    }
  }
  for (var i = -1; i <= 1; i++) {
    final x = o.dx + i * w * 0.18;
    c.drawRect(Rect.fromLTWH(x - w * 0.015, tier2.top - w * 0.14, w * 0.03, w * 0.14), Paint()..color = p.c);
    c.drawOval(Rect.fromCenter(center: Offset(x, tier2.top - w * 0.18), width: w * 0.04, height: w * 0.07),
        Paint()..color = const Color(0xFFFFC107));
  }
}

void _teaCup(ui.Canvas c, Rect a, _Palette p) {
  final o = a.center.translate(0, a.height * 0.1);
  final w = a.shortestSide * 0.6;
  c.drawOval(Rect.fromCenter(center: o.translate(0, w * 0.42), width: w * 1.3, height: w * 0.18), Paint()..color = p.c);
  final cup = Path()
    ..moveTo(o.dx - w / 2, o.dy - w * 0.2)
    ..lineTo(o.dx + w / 2, o.dy - w * 0.2)
    ..quadraticBezierTo(o.dx + w * 0.45, o.dy + w * 0.4, o.dx, o.dy + w * 0.4)
    ..quadraticBezierTo(o.dx - w * 0.45, o.dy + w * 0.4, o.dx - w / 2, o.dy - w * 0.2)
    ..close();
  c.drawPath(cup, Paint()..color = p.a);
  c.drawArc(Rect.fromCenter(center: o.translate(w * 0.52, w * 0.02), width: w * 0.3, height: w * 0.3), -math.pi / 2, math.pi, false,
      Paint()
        ..color = p.a
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06);
  final steam = Paint()
    ..color = p.b.withValues(alpha: 0.7)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w * 0.035
    ..strokeCap = StrokeCap.round;
  for (var i = -1; i <= 1; i++) {
    final x = o.dx + i * w * 0.18;
    c.drawPath(
        Path()
          ..moveTo(x, o.dy - w * 0.3)
          ..quadraticBezierTo(x + w * 0.08, o.dy - w * 0.45, x, o.dy - w * 0.6)
          ..quadraticBezierTo(x - w * 0.08, o.dy - w * 0.75, x, o.dy - w * 0.9),
        steam);
  }
}

void _mountains(ui.Canvas c, Rect a, _Palette p) {
  c.drawPath(
      Path()
        ..moveTo(a.left, a.bottom)
        ..lineTo(a.left + a.width * 0.3, a.top + a.height * 0.25)
        ..lineTo(a.left + a.width * 0.55, a.bottom)
        ..close(),
      Paint()..color = p.b);
  c.drawPath(
      Path()
        ..moveTo(a.left + a.width * 0.3, a.bottom)
        ..lineTo(a.left + a.width * 0.68, a.top + a.height * 0.1)
        ..lineTo(a.right, a.bottom)
        ..close(),
      Paint()..color = p.a);
  c.drawPath(
      Path()
        ..moveTo(a.left + a.width * 0.6, a.top + a.height * 0.26)
        ..lineTo(a.left + a.width * 0.68, a.top + a.height * 0.1)
        ..lineTo(a.left + a.width * 0.76, a.top + a.height * 0.26)
        ..close(),
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.9));
}

void _note(ui.Canvas c, Offset o, double s, Color color, {bool double = false}) {
  final paint = Paint()..color = color;
  c.save();
  c.translate(o.dx, o.dy);
  c.drawOval(Rect.fromCenter(center: Offset(0, s * 0.6), width: s * 0.55, height: s * 0.4), paint);
  c.drawRect(Rect.fromLTWH(s * 0.22, -s * 0.8, s * 0.07, s * 1.4), paint);
  if (double) {
    c.drawOval(Rect.fromCenter(center: Offset(s * 0.9, s * 0.45), width: s * 0.55, height: s * 0.4), paint);
    c.drawRect(Rect.fromLTWH(s * 1.12, -s * 0.95, s * 0.07, s * 1.4), paint);
    c.drawRect(Rect.fromLTWH(s * 0.22, -s * 0.8, s * 0.97, s * 0.16), paint);
  } else {
    c.drawPath(
        Path()
          ..moveTo(s * 0.29, -s * 0.8)
          ..quadraticBezierTo(s * 0.7, -s * 0.5, s * 0.55, -s * 0.1),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.07);
  }
  c.restore();
}

void _pin(ui.Canvas c, Offset o, double r, _Palette p) {
  c.drawOval(Rect.fromCenter(center: o.translate(0, r * 1.6), width: r * 1.4, height: r * 0.3), Paint()..color = p.c.withValues(alpha: 0.4));
  c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + r * 1.6)
        ..cubicTo(o.dx - r * 1.4, o.dy + r * 0.2, o.dx - r, o.dy - r, o.dx, o.dy - r)
        ..cubicTo(o.dx + r, o.dy - r, o.dx + r * 1.4, o.dy + r * 0.2, o.dx, o.dy + r * 1.6),
      Paint()..color = p.a);
  c.drawCircle(o.translate(0, -r * 0.1), r * 0.36, Paint()..color = p.b);
}

void _bell(ui.Canvas c, Offset o, double r, Color color, double tilt) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(tilt);
  c.drawPath(
      Path()
        ..moveTo(-r, r * 0.6)
        ..quadraticBezierTo(-r * 0.75, -r, 0, -r)
        ..quadraticBezierTo(r * 0.75, -r, r, r * 0.6)
        ..close(),
      Paint()..color = color);
  c.drawCircle(Offset(0, r * 0.75), r * 0.18, Paint()..color = color);
  c.restore();
}
