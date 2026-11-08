// lib/core/widgets/waz_components.dart
//
// The WazApp component kit that the redesigned screens are built from (design reference, Nov 2026):
// the brand mark, pill gradient buttons, pill segment tabs, tool tiles, grouped list rows, the premium
// banner, ring avatars, selection checks and a donut chart. Colours, spacing and radii come only from
// tokens.dart / waz_theme.dart.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../design/waz_theme.dart';

// -----------------------------------------------------------------------------
// Brand mark
// -----------------------------------------------------------------------------

/// Original WazApp mark on its app-icon tile: a white status ring (five segments), a save arrow
/// landing in a tray, and a sparkle in the ring's open segment. Same artwork as the launcher icon and
/// WazApp_Marketing_Assets/branding. Drawn in code (no third-party logo or asset).
class WazLogo extends StatelessWidget {
  const WazLogo({super.key, this.size = 64, this.semanticLabel = 'WazApp logo'});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _LogoTilePainter()),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: mark);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(child: mark),
    );
  }
}

class _LogoTilePainter extends CustomPainter {
  const _LogoTilePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final tile = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(s * 0.26));
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF22B455), Color(0xFF0E8540), Color(0xFF0B4D2C)],
          stops: [0, 0.55, 1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Offset.zero & size),
    );
    // Soft highlight from the top-left for depth.
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.6),
          radius: 0.9,
          colors: [Colors.white.withValues(alpha: 0.2), Colors.white.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    // The mark fills the middle 70% of the tile, as on the launcher icon.
    canvas.save();
    canvas.translate(s * 0.15, s * 0.15);
    const WazMarkPainter(sparkColor: Color(0xFFB8FFD0)).paint(canvas, Size.square(s * 0.7));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The bare WazApp mark (no tile) on a 100 x 100 design grid, scaled to the paint size.
/// [ring], [arrow] and [sparkle] (0..1) animate its parts on the splash screen.
class WazMarkPainter extends CustomPainter {
  const WazMarkPainter({
    this.ringColor = Colors.white,
    this.glyphColor = Colors.white,
    this.sparkColor = Colors.white,
    this.ring = 1,
    this.arrow = 1,
    this.sparkle = 1,
  });

  final Color ringColor;
  final Color glyphColor;
  final Color sparkColor;
  final double ring;
  final double arrow;
  final double sparkle;

  // Ring segments in degrees, clockwise from 12 o'clock; the 26..62 gap holds the sparkle.
  static const _segments = [(62.0, 118.0), (130.0, 186.0), (198.0, 254.0), (266.0, 322.0), (334.0, 386.0)];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Status ring, drawn progressively.
    final total = _segments.fold<double>(0, (s, e) => s + e.$2 - e.$1);
    var left = total * ring.clamp(0.0, 1.0);
    final rect = Rect.fromCircle(center: const Offset(50, 50), radius: 38);
    stroke.color = ringColor;
    for (final (a, b) in _segments) {
      if (left <= 0) break;
      final len = math.min(b - a, left);
      left -= b - a;
      canvas.drawArc(rect, (a - 90) * math.pi / 180, len * math.pi / 180, false, stroke);
    }

    // Save arrow landing in a tray (drops in as it appears).
    final a = arrow.clamp(0.0, 1.0);
    if (a > 0) {
      canvas.save();
      canvas.translate(0, (1 - a) * -10);
      stroke.color = glyphColor.withValues(alpha: glyphColor.a * a);
      canvas.drawLine(const Offset(50, 28), const Offset(50, 56), stroke);
      canvas.drawPath(
        Path()
          ..moveTo(39, 45.5)
          ..lineTo(50, 56.5)
          ..lineTo(61, 45.5),
        stroke,
      );
      canvas.drawPath(
        Path()
          ..moveTo(33, 61)
          ..lineTo(33, 64)
          ..arcToPoint(const Offset(38, 69), radius: const Radius.circular(5), clockwise: false)
          ..lineTo(62, 69)
          ..arcToPoint(const Offset(67, 64), radius: const Radius.circular(5), clockwise: false)
          ..lineTo(67, 61),
        stroke,
      );
      canvas.restore();
    }

    // Four-point sparkle in the open segment.
    if (sparkle > 0) {
      canvas.save();
      canvas.translate(77.5, 22.5);
      canvas.scale(sparkle);
      canvas.rotate((1 - sparkle.clamp(0.0, 1.0)) * math.pi / 2);
      canvas.drawPath(
        Path()
          ..moveTo(0, -11)
          ..cubicTo(1.2, -3, 3, -1.2, 11, 0)
          ..cubicTo(3, 1.2, 1.2, 3, 0, 11)
          ..cubicTo(-1.2, 3, -3, 1.2, -11, 0)
          ..cubicTo(-3, -1.2, -1.2, -3, 0, -11)
          ..close(),
        Paint()..color = sparkColor,
      );
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WazMarkPainter old) =>
      old.ring != ring ||
      old.arrow != arrow ||
      old.sparkle != sparkle ||
      old.ringColor != ringColor ||
      old.glyphColor != glyphColor ||
      old.sparkColor != sparkColor;
}

// -----------------------------------------------------------------------------
// Buttons
// -----------------------------------------------------------------------------

/// Full-width pill button with the brand gradient: "Next →", "Continue", "Save All (5)".
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.height = 52,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !loading;
    final fg = enabled ? Colors.white : scheme.onSurface.withValues(alpha: 0.45);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
        else if (icon != null)
          Icon(icon, size: 20, color: fg),
        if (loading || icon != null) const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ),
        if (trailingIcon != null && !loading) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: 20, color: fg),
        ],
      ],
    );
    final button = Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          height: height,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: enabled ? context.waz.brandGradient : null,
            color: enabled ? null : scheme.onSurface.withValues(alpha: 0.10),
            shadows: enabled
                ? [BoxShadow(color: kBrandGreen.withValues(alpha: 0.28), blurRadius: 14, offset: const Offset(0, 6))]
                : null,
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Small pill action used in app bars ("Save" in the editors).
class PillAction extends StatelessWidget {
  const PillAction({super.key, required this.label, required this.onPressed, this.busy = false});

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 36),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        onPressed: busy ? null : onPressed,
        child: busy
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(label),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Pill segment tabs
// -----------------------------------------------------------------------------

class SegmentTab<T> {
  const SegmentTab(this.value, this.label);
  final T value;
  final String label;
}

/// Green pill tabs ("WhatsApp (12) | WA Business (6)", "All (5) | Photos (3) | Videos (2)").
/// Scrolls horizontally when the labels do not fit, so large text never clips.
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    this.expand = false,
  });

  final List<SegmentTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onChanged;
  final EdgeInsetsGeometry padding;

  /// Share the width equally (two or three short tabs), otherwise size to content.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget pill(SegmentTab<T> t) {
      final on = t.value == selected;
      return Semantics(
        button: true,
        selected: on,
        label: t.label,
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(t.value),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: on ? scheme.primary : Colors.transparent,
              ),
              child: Text(
                t.label,
                maxLines: 1,
                style: AppTextStyles.labelLarge.copyWith(
                  color: on ? scheme.onPrimary : scheme.onSurfaceVariant,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final track = BoxDecoration(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
    );
    if (expand) {
      return Padding(
        padding: padding,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: track,
          child: Row(children: [for (final t in tabs) Expanded(child: pill(t))]),
        ),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: track,
        child: Row(mainAxisSize: MainAxisSize.min, children: [for (final t in tabs) pill(t)]),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Icon tiles, tool tiles, list rows
// -----------------------------------------------------------------------------

/// Rounded-square tinted icon used in tool grids and list rows.
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.color, this.background, this.size = 40});

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background ?? (color == null ? context.waz.tileBackground : fg.withValues(alpha: 0.14)),
          borderRadius: BorderRadius.circular(size * 0.3),
        ),
        child: Icon(icon, color: fg, size: size * 0.55),
      ),
    );
  }
}

/// Three-column grid of [ToolTile]s. Tile height follows the text scale (two label lines at any size),
/// so large system text never overflows a tile.
class ToolGrid extends StatelessWidget {
  const ToolGrid({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // padding (2 x 12) + icon 40 + gap 8 + two label lines (12 px, line height 1.33) + slack.
    final extent = 24 + 40 + 8 + scaler.scale(12) * 1.34 * 2 + 10;
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSpacing.sm + 2,
        crossAxisSpacing: AppSpacing.sm + 2,
        mainAxisExtent: extent < 104 ? 104 : extent,
      ),
      children: children,
    );
  }
}

/// Square tool card for the Home / Tools grids: icon tile above a short label.
class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.icon, required this.label, required this.onTap, this.hint});

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: hint == null ? label : '$label. $hint',
      excludeSemantics: true,
      child: Material(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.sm + 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTile(icon: icon, size: 40),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A white rounded card that groups [RowItem]s with hairline dividers (Settings, Permission setup).
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children, this.margin});

  final List<Widget> children;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: margin ?? const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(AppRadius.lg + 2),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: context.waz.softShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 68, color: scheme.outlineVariant.withValues(alpha: 0.6)),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// One list row: icon tile, title, optional subtitle and a trailing widget (chevron by default).
class RowItem extends StatelessWidget {
  const RowItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.showChevron = true,
    this.semanticLabel,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool showChevron;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trail =
        trailing ?? (onTap != null && showChevron ? Icon(Icons.chevron_right, color: scheme.onSurfaceVariant) : null);
    // Merged so a trailing control (a Switch) is announced with this row's title.
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
              child: Row(
                children: [
                  IconTile(icon: icon, color: iconColor, size: 40),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(title, style: AppTextStyles.titleSmall.copyWith(color: scheme.onSurface)),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      ],
                    ),
                  ),
                  if (trail != null) ...[const SizedBox(width: AppSpacing.sm), trail],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small uppercase-free group heading above a [RowGroup].
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: AppTextStyles.titleSmall.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Premium banner
// -----------------------------------------------------------------------------

/// The gold "Go Premium" strip from the Home design. [subtitle] must state the real offer.
class PremiumBanner extends StatelessWidget {
  const PremiumBanner({super.key, required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final waz = context.waz;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: waz.premiumGradient,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: kPremiumGold.withValues(alpha: 0.45)),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm + 4,
                AppSpacing.sm + 4,
                AppSpacing.sm + 4,
              ),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: kPremiumGold, size: 36),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.titleSmall.copyWith(color: waz.premiumOn, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          subtitle,
                          style: AppTextStyles.bodySmall.copyWith(color: waz.premiumOn.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(color: kPremiumGold, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Avatars, checks, badges
// -----------------------------------------------------------------------------

/// A circular image inside a status-style accent ring (Statuses rings row, gallery header).
class RingAvatar extends StatelessWidget {
  const RingAvatar({super.key, required this.child, this.size = 60, this.seen = false, this.ringWidth = 2.5});

  final Widget child;
  final double size;

  /// Seen items get a muted ring, new ones the bright accent ring.
  final bool seen;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: seen ? null : const SweepGradient(colors: [kBrandAccent, kBrandMint, kBrandGreen, kBrandAccent]),
        color: seen ? scheme.outlineVariant : null,
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).scaffoldBackgroundColor),
        child: ClipOval(
          child: ColoredBox(color: scheme.surfaceContainerHighest, child: child),
        ),
      ),
    );
  }
}

/// Round selection check drawn on media tiles.
class CircleCheck extends StatelessWidget {
  const CircleCheck({super.key, required this.checked, this.size = 22});
  final bool checked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? scheme.primary : Colors.black.withValues(alpha: 0.25),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: checked ? Icon(Icons.check, size: size * 0.65, color: scheme.onPrimary) : null,
    );
  }
}

/// Circular badge for a WhatsApp source. Generic chat / "B" glyphs, never the official logos.
class SourceBadge extends StatelessWidget {
  const SourceBadge({super.key, required this.business, this.size = 44});
  final bool business;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: business
                ? const [Color(0xFF1FB58F), Color(0xFF0B6E52)]
                : const [Color(0xFF3DDC6E), Color(0xFF0E8540)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        alignment: Alignment.center,
        child: business
            ? Text(
                'B',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.5,
                  height: 1,
                ),
              )
            : Icon(Icons.chat_rounded, color: Colors.white, size: size * 0.52),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Donut chart
// -----------------------------------------------------------------------------

class DonutSegment {
  const DonutSegment(this.value, this.color);
  final double value;
  final Color color;
}

/// Ring chart with a centred label (Storage Manager). Values are relative; the remainder is the track.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.segments,
    required this.total,
    required this.center,
    this.size = 120,
    this.stroke = 14,
  });

  final List<DonutSegment> segments;
  final double total;
  final Widget center;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _DonutPainter(segments, total, track, stroke),
        child: Center(child: center),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.total, this.track, this.stroke);
  final List<DonutSegment> segments;
  final double total;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final s in segments) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total).clamp(0.0, 1.0) * math.pi * 2;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.butt
          ..color = s.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.segments != segments || old.total != total || old.track != track;
}

// -----------------------------------------------------------------------------
// Time labels
// -----------------------------------------------------------------------------

/// "just now", "2m ago", "3h ago", "2d ago".
String relativeTime(DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  return '${d.inDays}d ago';
}

/// "10:24 AM".
String clockTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
}
