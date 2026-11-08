// lib/features/daily_discover/status_templates/design_preview.dart
//
// On-screen 9:16 preview of a design, painted by the same routine as the exported PNG.

import 'package:flutter/material.dart';

import 'design_renderer.dart';
import 'design_spec.dart';

class DesignPreview extends StatelessWidget {
  const DesignPreview({super.key, required this.spec, required this.content, this.radius = 14, this.semanticLabel});

  final DesignSpec spec;
  final DesignContent content;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel ?? '${spec.name} design: ${content.heading}',
      child: AspectRatio(
        aspectRatio: 9 / 16,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: RepaintBoundary(child: CustomPaint(painter: _DesignPainter(spec, content), size: Size.infinite)),
        ),
      ),
    );
  }
}

class _DesignPainter extends CustomPainter {
  _DesignPainter(this.spec, this.content);
  final DesignSpec spec;
  final DesignContent content;

  @override
  void paint(Canvas canvas, Size size) => paintDesign(canvas, size, spec, content);

  @override
  bool shouldRepaint(_DesignPainter old) => old.spec != spec || old.content != content;
}
