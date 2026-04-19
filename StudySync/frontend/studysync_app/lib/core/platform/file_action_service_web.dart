// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:convert';
import 'dart:html' as html;

import 'file_action_service.dart';

PlatformFileActions createPlatformFileActions() => _WebFileActions();

class _WebFileActions implements PlatformFileActions {
  @override
  Future<bool> exportTextFile({
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    try {
      final bytes = utf8.encode(content);
      _downloadBytes(bytes, filename, mimeType);
      return true;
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
    if (bytesBase64 == null || bytesBase64.isEmpty) {
      return false;
    }

    try {
      final bytes = base64Decode(bytesBase64);
      final blob = html.Blob([bytes], mimeType);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..target = '_blank'
        ..click();
      html.Url.revokeObjectUrl(url);
      return true;
    } catch (_) {
      return false;
    }
  }

  void _downloadBytes(List<int> bytes, String filename, String mimeType) {
    final blob = html.Blob([bytes], mimeType);
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..download = filename
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
