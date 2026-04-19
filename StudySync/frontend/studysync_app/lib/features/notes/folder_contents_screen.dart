//folder_contents_screen.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/platform/file_action_service.dart';
import '../../core/widgets/app_background.dart';
import '../../services/notes_repository.dart';

class FolderContentsScreen extends StatefulWidget {
  final NotesFolder folder;

  const FolderContentsScreen({super.key, required this.folder});

  @override
  State<FolderContentsScreen> createState() => _FolderContentsScreenState();
}

class _FolderContentsScreenState extends State<FolderContentsScreen>
    with SingleTickerProviderStateMixin {
  static const _imageExtensions = {'jpg', 'jpeg', 'png'};
  late NotesFolder _folder;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _folder = widget.folder;
    _tabController = TabController(length: 2, vsync: this);
    // Listen to tab changes to update the FAB icon/action
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _reloadFolder() async {
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;
    final folders = await NotesRepository.getFolders(ownerUsername: username);
    setState(() {
      _folder = folders.firstWhere((f) => f.id == _folder.id);
    });
  }

  // ================= FILES =================

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true,
    );

    if (result == null) return;

    final file = result.files.single;
    
    // On web, accessing file.path throws an exception
    final safePath = kIsWeb ? null : file.path;
    
    if (safePath == null && file.bytes == null) return;
    
    // Manually get extension to avoid web platform null issues
    final extension = _fileExtension(file.name, safePath ?? '').toLowerCase();
    
    // Validate extension manually
    if (!['pdf', 'jpg', 'jpeg', 'png'].contains(extension)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid file type. Only PDF and images are allowed.')),
        );
      }
      return;
    }
    if (!mounted) return;
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;

    await NotesRepository.addFile(
      _folder.id,
      username,
      NoteFile(
        id: const Uuid().v4(),
        name: file.name,
        path: safePath ?? '',
        type: extension == 'pdf' ? 'pdf' : 'image',
        bytesBase64: file.bytes == null ? null : base64Encode(file.bytes!),
        createdAt: DateTime.now(),
      ),
    );

    _reloadFolder();
  }

  void _openFile(NoteFile file) {
    platformFileActions
        .openStoredFile(
          fileName: file.name,
          mimeType: file.type == 'pdf'
              ? 'application/pdf'
              : 'image/${file.path.split('.').last.toLowerCase() == 'png' ? 'png' : 'jpeg'}',
          path: file.path,
          bytesBase64: file.bytesBase64,
        )
        .then((opened) {
          if (!opened && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('This file cannot be opened on this platform.'),
              ),
            );
          }
        });
  }

  Future<void> _deleteFile(NoteFile file) async {
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;
    await NotesRepository.deleteFile(_folder.id, username, file.id);
    _reloadFolder();
  }

  // ================= NOTES =================

  Future<void> _openNoteEditor({FolderNote? note}) async {
    final controller = TextEditingController(text: note?.content ?? '');

    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note == null ? 'New Note' : 'Edit Note'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Write your note…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (text == null || text.isEmpty) return;
    if (!mounted) return;
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;

    if (note != null) {
      await NotesRepository.deleteNote(_folder.id, username, note.id);
    }

    await NotesRepository.addNote(
      _folder.id,
      username,
      FolderNote(
        id: note?.id ?? const Uuid().v4(),
        content: text,
        createdAt: note?.createdAt ?? DateTime.now(),
      ),
    );

    _reloadFolder();
  }

  Future<void> _deleteNote(FolderNote note) async {
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;
    await NotesRepository.deleteNote(_folder.id, username, note.id);
    _reloadFolder();
  }

  bool _isImageFile(NoteFile file) {
    final extension = _fileExtension(file.name, file.path);
    return file.type == 'image' && _imageExtensions.contains(extension);
  }

  String _fileExtension(String name, String path) {
    final source = path.isNotEmpty ? path : name;
    final dot = source.lastIndexOf('.');
    if (dot == -1 || dot == source.length - 1) {
      return '';
    }
    return source.substring(dot + 1).toLowerCase();
  }

  Uint8List? _decodeBytes(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    try {
      return base64Decode(value);
    } catch (_) {
      return null;
    }
  }

  Widget _buildFilePreview(NoteFile file) {
    final bytes = _decodeBytes(file.bytesBase64);
    if (_isImageFile(file) && bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          bytes,
          height: 96,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFileIcon(file),
        ),
      );
    }

    return Container(
      height: 96,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _buildFileIcon(file),
    );
  }

  Widget _buildFileIcon(NoteFile file) {
    final isPdf = file.type == 'pdf';
    return Icon(
      isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file_rounded,
      size: 40,
      color: isPdf ? Colors.red : Colors.blue,
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(_folder.name),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: Responsive.isCompactWidth(context),
          tabs: const [
            Tab(text: 'Files'),
            Tab(text: 'Notes'),
          ],
        ),
      ),
      body: AppBackground(
        padding: Responsive.paddingAll(
          context,
          mobile: 12,
          tablet: 20,
          desktop: 24,
        ),
        child: TabBarView(
          controller: _tabController,
          children: [
            // ================= FILES TAB =================
            _folder.files.isEmpty
                ? Center(
                    child: Text(
                      'No files yet.\nUpload PDFs or images.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  )
                : GridView.builder(
                    itemCount: _folder.files.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: Responsive.adaptiveColumns(
                        context,
                        minTileWidth: 220,
                        minColumns: 1,
                        maxColumns: 4,
                      ),
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                    ),
                    itemBuilder: (_, i) {
                      final file = _folder.files[i];

                      return InkWell(
                        onTap: () => _openFile(file),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      file.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteFile(file),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildFilePreview(file),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // ================= NOTES TAB =================
            _folder.notes.isEmpty
                ? Center(
                    child: Text(
                      'No notes yet.\nCreate reminders for this folder.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    itemCount: _folder.notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final note = _folder.notes[i];

                      return InkWell(
                        onTap: () => _openNoteEditor(note: note),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  note.content,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: colors.textPrimary),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _deleteNote(note),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: _tabController.index == 0
            ? _pickFile // 📁 Files tab
            : () => _openNoteEditor(), // 📝 Notes tab
        child: Icon(
          _tabController.index == 0 ? Icons.upload_file : Icons.edit_note,
        ),
      ),
    );
  }
}
