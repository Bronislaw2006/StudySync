//folder_contents_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:open_file/open_file.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/widgets/app_background.dart';
import '../../services/notes_repository.dart';

class FolderContentsScreen extends StatefulWidget {
  final NotesFolder folder;

  const FolderContentsScreen({
    super.key,
    required this.folder,
  });

  @override
  State<FolderContentsScreen> createState() =>
      _FolderContentsScreenState();
}

class _FolderContentsScreenState extends State<FolderContentsScreen>
    with SingleTickerProviderStateMixin {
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
    final folders = await NotesRepository.getFolders();
    setState(() {
      _folder = folders.firstWhere((f) => f.id == _folder.id);
    });
  }

  // ================= FILES =================

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png'],
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.path == null) return;

    await NotesRepository.addFile(
      _folder.id,
      NoteFile(
        id: const Uuid().v4(),
        name: file.name,
        path: file.path!,
        type: file.extension == 'pdf' ? 'pdf' : 'image',
        createdAt: DateTime.now(),
      ),
    );

    _reloadFolder();
  }

  void _openFile(NoteFile file) {
    if (File(file.path).existsSync()) {
      OpenFile.open(file.path);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File not found')),
      );
    }
  }

  Future<void> _deleteFile(NoteFile file) async {
    await NotesRepository.deleteFile(_folder.id, file.id);
    _reloadFolder();
  }

  // ================= NOTES =================

  Future<void> _openNoteEditor({FolderNote? note}) async {
    final controller =
        TextEditingController(text: note?.content ?? '');

    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note == null ? 'New Note' : 'Edit Note'),
        content: TextField(
          controller: controller,
          maxLines: 8,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Write your note…',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (text == null || text.isEmpty) return;

    if (note != null) {
      await NotesRepository.deleteNote(_folder.id, note.id);
    }

    await NotesRepository.addNote(
      _folder.id,
      FolderNote(
        id: note?.id ?? const Uuid().v4(),
        content: text,
        createdAt: note?.createdAt ?? DateTime.now(),
      ),
    );

    _reloadFolder();
  }

  Future<void> _deleteNote(FolderNote note) async {
    await NotesRepository.deleteNote(_folder.id, note.id);
    _reloadFolder();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;
    final isAdmin = context.watch<AuthController>().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(_folder.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Files'),
            Tab(text: 'Notes'),
          ],
        ),
      ),
      body: AppBackground(
        padding: const EdgeInsets.all(24),
        child: TabBarView(
          controller: _tabController,
          children: [
            // ================= FILES TAB =================
            _folder.files.isEmpty
                ? Center(
                    child: Text(
                      'No files yet.\nUpload PDFs or images.',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: colors.textSecondary),
                    ),
                  )
                : GridView.builder(
                    itemCount: _folder.files.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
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
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(
                                    file.type == 'pdf'
                                        ? Icons.picture_as_pdf
                                        : Icons.image,
                                    size: 40,
                                    color: file.type == 'pdf'
                                        ? Colors.red
                                        : Colors.blue,
                                  ),
                                  if (isAdmin)
                                    IconButton(
                                      icon: const Icon(
                                          Icons.delete_outline),
                                      onPressed: () =>
                                          _deleteFile(file),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                file.name,
                                maxLines: 2,
                                overflow:
                                    TextOverflow.ellipsis,
                                style: TextStyle(
                                  color:
                                      colors.textPrimary,
                                ),
                              ),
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
                      style:
                          TextStyle(color: colors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    itemCount: _folder.notes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final note = _folder.notes[i];

                      return InkWell(
                        onTap: () =>
                            _openNoteEditor(note: note),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  note.content,
                                  maxLines: 3,
                                  overflow:
                                      TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color:
                                        colors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isAdmin)
                                IconButton(
                                  icon: const Icon(
                                      Icons.delete_outline),
                                  onPressed: () =>
                                      _deleteNote(note),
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
          _tabController.index == 0 
              ? Icons.upload_file 
              : Icons.edit_note,
        ),
      ),
    );
  }
}
