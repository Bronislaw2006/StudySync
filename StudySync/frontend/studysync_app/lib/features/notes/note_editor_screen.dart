//note_editor_screen.dart
import 'package:flutter/material.dart';

/// ⚠️ NOTE:
/// This screen is intentionally deprecated.
///
/// The app has moved from text-based notes to
/// folder-based file notes (PDFs, images, etc.).
///
/// Keeping this file prevents build errors
/// from old imports or routes.
class NoteEditorScreen extends StatelessWidget {
  const NoteEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Editor'),
      ),
      body: const Center(
        child: Text(
          'Text notes have been replaced by\nfolder-based file notes.\n\nPlease upload PDFs or images inside folders.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
