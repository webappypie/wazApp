// lib/core/app_info.dart
//
// Installed version/build (from the platform, not a hard-coded string) and the store links used by
// Settings > Rate / Share. The package ID is the one in android/app/build.gradle.kts.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

abstract final class AppLinks {
  static const packageId = 'com.webappypie.wazapp';
  static final playStoreApp = Uri.parse('market://details?id=$packageId');
  static final playStoreWeb = Uri.parse('https://play.google.com/store/apps/details?id=$packageId');
}

class AppVersionInfo {
  const AppVersionInfo(this.version, this.build);
  final String version;
  final String build;

  String get label => build.isEmpty ? version : '$version (build $build)';
}

final appVersionProvider = FutureProvider<AppVersionInfo>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return AppVersionInfo(info.version, info.buildNumber);
});
