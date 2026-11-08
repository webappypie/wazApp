// lib/features/daily_discover/status_templates/design_export_service.dart
//
// Renders a Daily Discover design to a 1080x1920 PNG on the device and adds it to the library as a
// "created" item (the library verifies it by decoding it back). Nothing is uploaded.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/error/app_error.dart';
import '../../library/data/library_service.dart';
import '../../library/domain/library_models.dart';
import 'design_renderer.dart';
import 'design_spec.dart';

class DesignExportService {
  DesignExportService({required this.library, required this.tempDir, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final LibraryService library;
  final Directory tempDir;
  final DateTime Function() _clock;

  Future<SavedMedia> export(DesignSpec spec, DesignContent content) async {
    if (content.isEmpty) throw const FileOperationError(message: 'Add a greeting or message first.');
    ui.Image? image;
    File? temp;
    try {
      image = await renderDesignImage(spec, content);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FileOperationError(message: 'The status could not be rendered.');
      await tempDir.create(recursive: true);
      final stamp = _clock();
      temp = File(p.join(tempDir.path, 'discover_${stamp.microsecondsSinceEpoch}.png'));
      await temp.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      String two(int n) => n.toString().padLeft(2, '0');
      return await library.addCreatedFile(
        temp.path,
        fileName: 'wish_${stamp.year}${two(stamp.month)}${two(stamp.day)}_${two(stamp.hour)}${two(stamp.minute)}${two(stamp.second)}.png',
        mimeType: 'image/png',
        kind: MediaKind.image,
        sourceType: SourceType.created,
        expectedWidth: kDesignExportSize.width.round(),
        expectedHeight: kDesignExportSize.height.round(),
      );
    } on AppError {
      rethrow;
    } on FileSystemException catch (e) {
      final low = (e.osError?.errorCode == 28) || e.message.contains('No space');
      throw MediaAccessError(
        low ? MediaFailure.lowStorage : MediaFailure.unknown,
        message: low ? 'Not enough free storage to save.' : 'The status could not be saved.',
        cause: e,
      );
    } finally {
      image?.dispose();
      if (temp != null && await temp.exists()) {
        try {
          await temp.delete();
        } on FileSystemException {
          // The OS reclaims the temp directory.
        }
      }
    }
  }
}
