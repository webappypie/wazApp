// lib/core/router/app_router.dart
//
// go_router setup: splash, onboarding, a five-tab shell (Home / Statuses / Saved / Tools / Settings,
// as in the design reference) and full-screen viewers, editors and secondary pages.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/create/presentation/create_screen.dart';
import '../../features/daily_discover/daily_discover/discover_navigation.dart';
import '../../features/premium/presentation/premium_screen.dart';
import '../../features/settings/presentation/help_pages.dart';
import '../../features/settings/presentation/settings_pages.dart';
import '../../features/status/presentation/statuses_screen.dart';
import '../../features/status_maker/presentation/templates_screen.dart';
import '../../integrations/wapcentral/promo/promotions_screen.dart';
import '../../integrations/wapcentral/notifications/notifications_ui.dart';
import '../../features/editor/presentation/photo_editor_screen.dart';
import '../../features/library/presentation/saved_screen.dart';
import '../../features/library/presentation/viewer_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/permissions/presentation/permission_setup_screen.dart';
import '../../features/private_folder/presentation/private_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/status/domain/status_models.dart';
import '../../features/storage_manager/presentation/storage_screen.dart';
import '../../features/status/presentation/home_screen.dart';
import '../../features/status/presentation/source_screen.dart';
import '../../features/status/presentation/status_preview_screen.dart';
export '../../features/status/presentation/status_preview_screen.dart' show StatusViewerArgs;
import '../../features/video_editor/presentation/video_editor_screen.dart';
import '../../features/status_maker/presentation/status_maker_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const setup = '/setup';
  static const source = '/source';
  static const notifications = '/notifications';
  static const notificationPreferences = '/notification-preferences';
  static const home = '/';
  static const statuses = '/statuses';
  static const saved = '/saved';
  static const tools = '/tools';
  static const templates = '/templates';
  static const premium = '/premium';
  static const promotions = '/promotions';
  static const accessSettings = '/settings-access';
  static const appLock = '/settings-lock';
  static const about = '/about';
  static const help = '/help';
  static const settings = '/settings';
  static const viewer = '/viewer';
  static const statusPreview = '/status-preview';
  static const photoEditor = '/photo-editor';
  static const videoEditor = '/video-editor';
  static const statusMaker = '/status-maker';

  /// The former Create tab is now the Tools tab.
  static const create = tools;
  static const private = '/private';
  static const storage = '/storage';
}

GoRouter buildRouter() => GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
    GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingScreen()),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, _) =>
          NotificationsScreen(onOpenPreferences: () => context.push(AppRoutes.notificationPreferences)),
    ),
    GoRoute(path: AppRoutes.notificationPreferences, builder: (_, _) => const NotificationPreferencesScreen()),
    GoRoute(
      path: '${AppRoutes.source}/:key',
      builder: (_, state) {
        final app = StatusApp.fromKey(state.pathParameters['key']);
        final day = DateTime.tryParse(state.uri.queryParameters['day'] ?? '');
        return app == null ? const _BadRoute() : SourceScreen(app: app, day: day);
      },
    ),
    GoRoute(path: AppRoutes.setup, builder: (_, _) => const PermissionSetupScreen()),
    GoRoute(
      path: AppRoutes.viewer,
      builder: (_, state) {
        final args = state.extra;
        if (args is! ViewerArgs) return const _BadRoute();
        return ViewerScreen(args: args);
      },
    ),
    GoRoute(
      path: AppRoutes.statusPreview,
      builder: (_, state) {
        final extra = state.extra;
        if (extra is StatusViewerArgs) return StatusPreviewScreen(item: extra.items[extra.index], group: extra.items);
        if (extra is! StatusItem) return const _BadRoute();
        return StatusPreviewScreen(item: extra);
      },
    ),
    GoRoute(
      path: AppRoutes.photoEditor,
      builder: (_, state) {
        final id = state.extra;
        if (id is! String) return const _BadRoute();
        return PhotoEditorScreen(mediaId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.videoEditor,
      builder: (_, state) {
        final id = state.extra;
        if (id is! String) return const _BadRoute();
        return VideoEditorScreen(mediaId: id);
      },
    ),
    GoRoute(path: AppRoutes.storage, builder: (_, _) => const StorageScreen()),
    GoRoute(
      path: AppRoutes.statusMaker,
      builder: (_, state) => StatusMakerScreen(initialTemplateId: state.extra is String ? state.extra as String : null),
    ),
    GoRoute(
      path: AppRoutes.templates,
      builder: (_, state) => TemplatesScreen(pickMode: state.extra == true),
    ),
    GoRoute(path: AppRoutes.private, builder: (_, _) => const PrivateScreen()),
    GoRoute(path: AppRoutes.premium, builder: (_, _) => const PremiumScreen()),
    GoRoute(path: AppRoutes.promotions, builder: (_, _) => const PromotionsScreen()),
    GoRoute(path: AppRoutes.accessSettings, builder: (_, _) => const AccessSettingsPage()),
    GoRoute(path: AppRoutes.appLock, builder: (_, _) => const AppLockPage()),
    GoRoute(path: AppRoutes.about, builder: (_, _) => const AboutPage()),
    GoRoute(
      path: AppRoutes.help,
      builder: (_, state) =>
          state.extra is HelpTopic ? HelpPage(topic: state.extra as HelpTopic) : const HelpCenterPage(),
    ),
    GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()),
    ...discoverRoutes,
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: AppRoutes.statuses, builder: (_, _) => const StatusesScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: AppRoutes.saved, builder: (_, _) => const SavedScreen())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: AppRoutes.tools, builder: (_, _) => const CreateScreen())],
        ),
      ],
    ),
  ],
);

/// Shown if a route is opened without its required arguments (e.g. after process death).
class _BadRoute extends StatelessWidget {
  const _BadRoute();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: FilledButton(onPressed: () => context.go(AppRoutes.home), child: const Text('Back to home')),
    ),
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_large_outlined),
              selectedIcon: Icon(Icons.donut_large_rounded),
              label: 'Statuses',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.handyman_outlined),
              selectedIcon: Icon(Icons.handyman),
              label: 'Tools',
            ),
          ],
        ),
      ),
    );
  }
}
