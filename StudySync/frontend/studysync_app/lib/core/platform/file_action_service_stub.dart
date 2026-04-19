import 'file_action_service.dart';

PlatformFileActions createPlatformFileActions() => _UnsupportedFileActions();

class _UnsupportedFileActions implements PlatformFileActions {
  @override
  Future<bool> exportTextFile({
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    return false;
  }

  @override
  Future<bool> openStoredFile({
    required String fileName,
    required String mimeType,
    String? path,
    String? bytesBase64,
  }) async {
    return false;
  }
}
