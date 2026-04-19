import 'file_action_service_stub.dart'
    if (dart.library.io) 'file_action_service_io.dart'
    if (dart.library.html) 'file_action_service_web.dart';

abstract class PlatformFileActions {
  Future<bool> openStoredFile({
    required String fileName,
    required String mimeType,
    String? path,
    String? bytesBase64,
  });

  Future<bool> exportTextFile({
    required String filename,
    required String content,
    required String mimeType,
  });
}

final PlatformFileActions platformFileActions = createPlatformFileActions();
