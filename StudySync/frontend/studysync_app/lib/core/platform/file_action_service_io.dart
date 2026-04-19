import 'dart:convert';
import 'dart:io';

import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';

import 'file_action_service.dart';

PlatformFileActions createPlatformFileActions() => _IoFileActions();

class _IoFileActions implements PlatformFileActions {
  @override
  Future<bool> exportTextFile({
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$filename');
      await file.writeAsString(content);
      final result = await OpenFile.open(file.path);
      return result.type == ResultType.done;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openStoredFile({
    required String fileName,
    required String mimeType,
    String? path,
    String? bytesBase64,
  }) async {
    try {
      if (path != null && path.isNotEmpty) {
        final file = File(path);
        if (await file.exists()) {
          final result = await OpenFile.open(path);
          return result.type == ResultType.done;
        }
      }

      if (bytesBase64 == null || bytesBase64.isEmpty) {
        return false;
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(base64Decode(bytesBase64), flush: true);
      final result = await OpenFile.open(file.path);
      return result.type == ResultType.done;
    } catch (_) {
      return false;
    }
  }
}
