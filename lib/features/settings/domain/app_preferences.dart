// lib/features/settings/domain/app_preferences.dart
//
// Local display preferences that Settings exposes and screens really use.
//
//   Media grid size  tile width for the Statuses, Saved and Private Folder grids.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MediaGridSize {
  compact('Compact', 'More items per row', 110),
  standard('Standard', 'Balanced (default)', 140),
  large('Large', 'Bigger previews', 180);

  const MediaGridSize(this.label, this.hint, this.maxTileExtent);
  final String label;
  final String hint;

  /// SliverGridDelegateWithMaxCrossAxisExtent.maxCrossAxisExtent for media grids.
  final double maxTileExtent;
}

const kMediaGridKey = 'media_grid_size_v1';

class MediaGridSizeNotifier extends Notifier<MediaGridSize> {
  @override
  MediaGridSize build() {
    _load();
    return MediaGridSize.standard;
  }

  Future<void> _load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(kMediaGridKey);
      final match = MediaGridSize.values.where((v) => v.name == raw);
      if (match.isNotEmpty && ref.mounted) state = match.first;
    } catch (_) {
      // Keep the default.
    }
  }

  Future<void> set(MediaGridSize size) async {
    state = size;
    try {
      await (await SharedPreferences.getInstance()).setString(kMediaGridKey, size.name);
    } catch (_) {
      // Applies for this session.
    }
  }
}

final mediaGridSizeProvider = NotifierProvider<MediaGridSizeNotifier, MediaGridSize>(MediaGridSizeNotifier.new);
