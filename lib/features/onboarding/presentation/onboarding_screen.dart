// lib/features/onboarding/presentation/onboarding_screen.dart
//
// Three intro pages (design reference: Onboarding 1-3) that explain the app before anything is
// requested (docs/MASTER_PRD.md). No permission is asked here; "Get Started" and "Skip" lead to the
// guided permission setup (/setup), where every item is requested only when the user taps it.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/waz_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../core/widgets/waz_components.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Art { save, edit, private }

class _Page {
  const _Page(this.art, this.title, this.body);
  final _Art art;
  final String title;
  final String body;
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;
  static const _pages = [
    _Page(
      _Art.save,
      'Save WhatsApp\nStatuses Easily',
      'Download photos and videos you have viewed in WhatsApp and WhatsApp Business. WazApp only reads the folder '
          'you choose and never uploads anything.',
    ),
    _Page(
      _Art.edit,
      'Edit & Customize\nYour Media',
      'Photo and video editing tools, plus text statuses in English or हिन्दी. Your originals are never changed.',
    ),
    _Page(
      _Art.private,
      'Keep Your\nMedia Private',
      'Hide saved media in a Private Folder that can ask for your fingerprint, face or screen lock.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The intro is not "complete" until the permission setup is finished or skipped there.
  void _next() => context.go(AppRoutes.setup);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = _page == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.card(context),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: TextButton(onPressed: _next, child: const Text('Skip')),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) {
                  final p = _pages[i];
                  // Scrollable so large system text or a small screen never overflows the page.
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Illustration(art: p.art),
                          const SizedBox(height: AppSpacing.xl),
                          Semantics(
                            header: true,
                            child: Text(
                              p.title,
                              style: AppTextStyles.headlineMedium.copyWith(fontWeight: FontWeight.w800, height: 1.18),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            p.body,
                            style: AppTextStyles.bodyLarge.copyWith(color: scheme.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Semantics(
              label: 'Page ${_page + 1} of ${_pages.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.base),
                      margin: const EdgeInsets.all(4),
                      width: i == _page ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page ? scheme.primary : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
              child: GradientButton(
                label: last ? 'Get Started' : 'Next',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: last
                    ? _next
                    : () => _controller.nextPage(
                        duration: AppMotion.of(context, AppMotion.base),
                        curve: AppMotion.standard,
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Text(
                'Independent app, not affiliated with WhatsApp or Meta.',
                style: AppTextStyles.bodySmall.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Code-drawn illustration on a soft green disc: stacked media cards with a badge per page.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.art});
  final _Art art;

  @override
  Widget build(BuildContext context) {
    const size = 230.0;
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget card({
      required double w,
      required double h,
      required double angle,
      required List<Color> colors,
      Widget? child,
    }) => Transform.rotate(
      angle: angle,
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          boxShadow: const [BoxShadow(color: Color(0x2A0B4D2C), blurRadius: 18, offset: Offset(0, 8))],
        ),
        padding: const EdgeInsets.all(6),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: colors, begin: Alignment.topCenter, end: Alignment.bottomCenter),
            ),
            child: child ?? const _Landscape(),
          ),
        ),
      ),
    );

    Widget badge(IconData icon, {double size = 64}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: context.waz.brandGradient,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [BoxShadow(color: Color(0x330F8A43), blurRadius: 16, offset: Offset(0, 6))],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );

    final art = switch (this.art) {
      _Art.save => Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 30,
            top: 54,
            child: card(w: 92, h: 112, angle: -0.18, colors: const [Color(0xFF7DD3FC), Color(0xFF34D399)]),
          ),
          Positioned(
            right: 34,
            top: 34,
            child: card(
              w: 96,
              h: 150,
              angle: 0.08,
              colors: const [Color(0xFFFDE68A), Color(0xFFF59E0B)],
              child: const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 36)),
            ),
          ),
          Positioned(right: 26, bottom: 30, child: badge(Icons.download_rounded)),
        ],
      ),
      _Art.edit => Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 36,
            top: 44,
            child: card(w: 140, h: 120, angle: -0.06, colors: const [Color(0xFF93C5FD), Color(0xFF22C55E)]),
          ),
          Positioned(right: 30, top: 30, child: badge(Icons.brush_rounded, size: 58)),
          Positioned(left: 70, bottom: 30, child: badge(Icons.tune_rounded, size: 52)),
        ],
      ),
      _Art.private => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 120,
            height: 128,
            margin: const EdgeInsets.only(top: 40),
            decoration: BoxDecoration(
              gradient: context.waz.brandGradient,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [BoxShadow(color: Color(0x400F8A43), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: const Icon(Icons.fingerprint_rounded, color: Colors.white, size: 60),
          ),
          Positioned(
            top: 22,
            child: Container(
              width: 76,
              height: 64,
              decoration: BoxDecoration(
                border: Border.all(color: kBrandGreen, width: 12),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
              ),
            ),
          ),
        ],
      ),
    };

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: dark
                  ? const [Color(0xFF1E4A31), Color(0xFF12291C)]
                  : const [Color(0xFFE3F8EA), Color(0xFFF4FCF6)],
            ),
          ),
          child: art,
        ),
      ),
    );
  }
}

/// Minimal sun-and-hills scene used inside the illustration cards.
class _Landscape extends StatelessWidget {
  const _Landscape();

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _LandscapePainter(), child: const SizedBox.expand());
}

class _LandscapePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.7, h * 0.3), w * 0.12, Paint()..color = const Color(0xFFFFF7D6));
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.78)
        ..quadraticBezierTo(w * 0.3, h * 0.45, w * 0.55, h * 0.7)
        ..quadraticBezierTo(w * 0.8, h * 0.5, w, h * 0.68)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF15803D),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
