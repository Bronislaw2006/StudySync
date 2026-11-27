//notes_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/constants/responsive.dart';
import '../../core/widgets/app_background.dart';
import '../../services/notes_repository.dart';
import 'folder_contents_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<NotesFolder> _folders = [];

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) {
      setState(() => _folders = []);
      return;
    }
    final data = await NotesRepository.getFolders(ownerUsername: username);
    if (!mounted) return;
    setState(() => _folders = data);
  }

  Future<void> _createFolder() async {
    final controller = TextEditingController();
    final colors = context.read<ThemeController>().colors;

    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: colors.card,
        title: Text(
          'Create Folder',
          style: TextStyle(color: colors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Folder name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.isEmpty) return;
    if (!mounted) return;
    final username = context.read<AuthController>().username;
    if (username == null || username.isEmpty) return;

    await NotesRepository.createFolder(
      NotesFolder(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        ownerUsername: username,
        createdAt: DateTime.now(),
        files: [],
        notes: [],
      ),
    );

    _loadFolders();
  }

  Future<void> _confirmDeleteFolder(NotesFolder folder) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Folder'),
        content: Text(
          'Delete "${folder.name}"?\nAll files and notes will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      final username = context.read<AuthController>().username;
      if (username == null || username.isEmpty) return;
      await NotesRepository.deleteFolder(folder.id, username);
      _loadFolders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ThemeController>().colors;

    return AppBackground(
      padding: Responsive.paddingAll(
        context,
        mobile: 12,
        tablet: 20,
        desktop: 32,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Notes',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: ElevatedButton.icon(
                  onPressed: _createFolder,
                  icon: const Icon(Icons.create_new_folder),
                  label: const Text('New Folder'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              itemCount: _folders.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.adaptiveColumns(
                  context,
                  minTileWidth: Responsive.isCompactWidth(context) ? 150 : 180,
                  minColumns: 1,
                  maxColumns: 4,
                ),
                crossAxisSpacing: Responsive.padding(context),
                mainAxisSpacing: Responsive.padding(context),
                childAspectRatio: Responsive.isMobile(context) ? 1.1 : 1.25,
              ),
              itemBuilder: (_, i) {
                final folder = _folders[i];
                return InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FolderContentsScreen(folder: folder),
                      ),
                    );
                    _loadFolders();
                  },
                  child: Card(
                    child: Stack(
                      children: [
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              folder.name,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _confirmDeleteFolder(folder),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
