// lib/features/daily_discover/status_templates/design_renderer.dart
//
// Paints a DesignSpec + DesignContent with dart:ui. The same routine draws the small gallery previews,
// the editor preview and the exported 1080x1920 PNG, so what users see is what they share.
// Devanagari is shaped by HarfBuzz; every style falls back to the bundled Hind font.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../editor/domain/edit_state.dart' show fontByKey, kDevanagariFallbackFamily;
import '../../status_maker/domain/status_templates.dart' show containsDevanagari;
import 'design_spec.dart';
import 'motifs.dart';

const ui.Size kDesignExportSize = ui.Size(1080, 1920);

/// Longest heading / message the editor accepts; layouts are tuned to fit these.
const int kMaxHeadingChars = 60;
const int kMaxMessageChars = 280;
const int kMaxSignatureChars = 40;

void paintDesign(ui.Canvas c, ui.Size size, DesignSpec spec, DesignContent content) {
  final w = size.width, h = size.height;
  final full = Offset.zero & size;
  c.save();
  c.clipRect(full);
  _background(c, size, spec);

  final seed = spec.id.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  final motifRect = switch (spec.layout) {
    DesignLayout.centerStack => Rect.fromLTWH(w * 0.2, h * 0.07, w * 0.6, h * 0.27),
    DesignLayout.topHeading => Rect.fromLTWH(0, h * 0.7, w, h * 0.3),
    DesignLayout.bottomCard => Rect.fromLTWH(w * 0.05, h * 0.06, w * 0.9, h * 0.44),
    DesignLayout.framed => Rect.fromLTWH(w * 0.3, h * 0.08, w * 0.4, h * 0.17),
    DesignLayout.leftAligned => Rect.fromLTWH(w * 0.42, h * 0.64, w * 0.55, h * 0.3),
  };
  paintMotif(c, spec.motif, spec.motif.isScatter ? full : motifRect, size, spec.motifColors, seed);

  if (spec.layout == DesignLayout.framed) {
    final frame = Paint()
      ..color = spec.headingColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.006;
    c.drawRect(Rect.fromLTWH(w * 0.04, w * 0.04, w * 0.92, h - w * 0.08), frame);
    c.drawRect(Rect.fromLTWH(w * 0.065, w * 0.065, w * 0.87, h - w * 0.13), frame..strokeWidth = w * 0.002);
  }

  // Text region for each layout.
  final (Rect textBox, TextAlign align) = switch (spec.layout) {
    DesignLayout.centerStack => (Rect.fromLTWH(w * 0.09, h * 0.37, w * 0.82, h * 0.47), TextAlign.center),
    DesignLayout.topHeading => (Rect.fromLTWH(w * 0.09, h * 0.08, w * 0.82, h * 0.6), TextAlign.center),
    DesignLayout.bottomCard => (Rect.fromLTWH(w * 0.12, h * 0.555, w * 0.76, h * 0.33), TextAlign.center),
    DesignLayout.framed => (Rect.fromLTWH(w * 0.13, h * 0.28, w * 0.74, h * 0.56), TextAlign.center),
    DesignLayout.leftAligned => (Rect.fromLTWH(w * 0.09, h * 0.12, w * 0.8, h * 0.5), TextAlign.left),
  };

  if (spec.layout == DesignLayout.bottomCard) {
    final panel = RRect.fromRectAndRadius(textBox.inflate(w * 0.05), Radius.circular(w * 0.06));
    c.drawRRect(panel, Paint()..color = spec.panelColor ?? const Color(0x8C000000));
  }

  _paintText(c, size, spec, content, textBox, align);

  // Signature and footer (attribution) along the bottom.
  var bottom = h * 0.955;
  if (content.footer.trim().isNotEmpty) {
    final fp = _painter(content.footer.trim(), spec.bodyFont, w * 0.026, spec.bodyColor.withValues(alpha: 0.8),
        maxWidth: w * 0.86, align: TextAlign.center, maxLines: 2);
    fp.paint(c, Offset((w - fp.width) / 2, bottom - fp.height));
    bottom -= fp.height + h * 0.012;
    fp.dispose();
  }
  if (content.signature.trim().isNotEmpty) {
    final sp = _painter(content.signature.trim(), spec.headingFont, w * 0.042, spec.headingColor,
        maxWidth: w * 0.8, align: TextAlign.center, maxLines: 1);
    final y = spec.layout == DesignLayout.bottomCard ? h * 0.905 : bottom - sp.height - h * 0.01;
    sp.paint(c, Offset((w - sp.width) / 2, y));
    sp.dispose();
  }
  c.restore();
}

Future<ui.Image> renderDesignImage(DesignSpec spec, DesignContent content, {ui.Size size = kDesignExportSize}) {
  final recorder = ui.PictureRecorder();
  paintDesign(ui.Canvas(recorder), size, spec, content);
  final picture = recorder.endRecording();
  final image = picture.toImage(size.width.round(), size.height.round());
  picture.dispose();
  return image;
}

/// Heading and message fitted together into [box]: both shrink (heading first) until they fit.
/// Returns whether the text fitted at or above the minimum size (exposed for tests).
bool _paintText(ui.Canvas c, ui.Size size, DesignSpec spec, DesignContent content, Rect box, TextAlign align) {
  final w = size.width;
  final heading = content.heading.trim();
  final message = content.message.trim();
  var hs = w * (spec.layout == DesignLayout.topHeading ? 0.12 : 0.1);
  var ms = w * 0.055;
  final gap = w * 0.035;
  TextPainter? hp, mp;
  var fitted = false;
  for (var i = 0; i < 40; i++) {
    hp?.dispose();
    mp?.dispose();
    hp = heading.isEmpty ? null : _painter(heading, spec.headingFont, hs, spec.headingColor, maxWidth: box.width, align: align);
    mp = message.isEmpty ? null : _painter(message, spec.bodyFont, ms, spec.bodyColor, maxWidth: box.width, align: align);
    final total = (hp?.height ?? 0) + (mp?.height ?? 0) + (hp != null && mp != null ? gap : 0);
    if (total <= box.height) {
      fitted = true;
      break;
    }
    if (hs > w * 0.06) hs *= 0.93;
    if (ms > w * 0.03) ms *= 0.95;
    if (hs <= w * 0.06 && ms <= w * 0.03) break;
  }
  final total = (hp?.height ?? 0) + (mp?.height ?? 0) + (hp != null && mp != null ? gap : 0);
  // topHeading pins the heading to the top; the others centre the block vertically.
  var y = spec.layout == DesignLayout.topHeading || spec.layout == DesignLayout.leftAligned
      ? box.top
      : box.top + math.max(0, (box.height - total) / 2);
  double xFor(TextPainter p) => align == TextAlign.left ? box.left : box.left + (box.width - p.width) / 2;
  if (hp != null) {
    hp.paint(c, Offset(xFor(hp), y));
    y += hp.height + gap;
    if (spec.layout == DesignLayout.leftAligned) {
      c.drawRect(Rect.fromLTWH(box.left, y - gap * 0.6, w * 0.16, w * 0.008), Paint()..color = spec.headingColor);
    }
  }
  if (mp != null) {
    if (spec.layout == DesignLayout.topHeading) y = math.max(y, box.top + box.height * 0.45 - mp.height / 2);
    mp.paint(c, Offset(xFor(mp), y));
  }
  hp?.dispose();
  mp?.dispose();
  return fitted;
}

TextPainter _painter(String text, String fontKey, double size, Color color,
    {required double maxWidth, required TextAlign align, int? maxLines}) {
  final font = fontByKey(fontKey);
  final dev = containsDevanagari(text);
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        // Pacifico and Poppins have no Devanagari: use the fallback directly so Hindi keeps one consistent face.
        fontFamily: dev && (fontKey == 'pacifico' || fontKey == 'poppins') ? kDevanagariFallbackFamily : font.family,
        fontFamilyFallback: const [kDevanagariFallbackFamily],
        fontSize: size,
        height: dev ? 1.45 : 1.25,
        fontWeight: font.bold ? FontWeight.w700 : FontWeight.w400,
        color: color,
        shadows: [Shadow(color: const Color(0x55000000), blurRadius: size * 0.12, offset: Offset(0, size * 0.04))],
      ),
    ),
    textAlign: align,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '…',
  )..layout(maxWidth: maxWidth);
}

void _background(ui.Canvas c, ui.Size s, DesignSpec spec) {
  final rect = Offset.zero & s;
  final colors = spec.bgColors.isEmpty ? const [Color(0xFF0B4D2C)] : spec.bgColors;
  final paint = Paint();
  if (spec.bg == DesignBg.solid || colors.length == 1) {
    paint.color = colors.first;
  } else if (spec.bg == DesignBg.radial) {
    paint.shader = ui.Gradient.radial(rect.center.translate(0, -s.height * 0.15), s.longestSide * 0.7, colors,
        [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)]);
  } else {
    final d = Offset(math.cos(spec.angle), math.sin(spec.angle));
    final half = s.longestSide / 2;
    paint.shader = ui.Gradient.linear(rect.center - d * half, rect.center + d * half, colors,
        [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)]);
  }
  c.drawRect(rect, paint);
}
