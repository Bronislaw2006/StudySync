import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/auth_service.dart';
import '../../core/constants/responsive.dart';
import '../../core/platform/file_action_service.dart';
import '../../models/groups_model.dart';
import '../../services/groups_repository.dart';
import '../../services/tests_repository.dart';
import '../tests/adaptive_test_runner_screen.dart';
import '../tests/test_creator_screen.dart';

class GroupDetailsScreen extends StatefulWidget {
  final StudyGroup group;

  const GroupDetailsScreen({super.key, required this.group});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen>
    with SingleTickerProviderStateMixin {
  static const _imageExtensions = {'jpg', 'jpeg', 'png'};
  late StudyGroup _group;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _group = widget.group;
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    try {
      final groups = await GroupsRepository.getGroups();
      final updated = groups.firstWhere((g) => g.id == _group.id);
      if (mounted) setState(() => _group = updated);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not refresh group')),
        );
      }
    }
  }

  Future<void> _addAnnouncement() async {
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    final controller = TextEditingController();

    final text = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("New Announcement"),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Write an announcement for this group...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text("Post"),
          ),
        ],
      ),
    );

    if (text == null || text.isEmpty) return;

    await GroupsRepository.addPost(
      _group.id,
      GroupPost(
        id: const Uuid().v4(),
        content: text,
        createdAt: DateTime.now(),
      ),
      actorUsername,
    );

    _reload();
  }

  Future<void> _createTest() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TestCreatorScreen(groupId: _group.id, groupName: _group.name),
      ),
    );
    if (ok == true) await _reload();
  }

  Future<void> _pickMaterial() async {
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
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

    await GroupsRepository.addMaterial(
      _group.id,
      GroupMaterial(
        id: const Uuid().v4(),
        name: file.name,
        path: safePath ?? '',
        type: extension == 'pdf' ? 'pdf' : 'image',
        bytesBase64: file.bytes == null ? null : base64Encode(file.bytes!),
        createdAt: DateTime.now(),
      ),
      actorUsername,
    );

    await _reload();
  }

  void _openMaterial(GroupMaterial material) {
    platformFileActions
        .openStoredFile(
          fileName: material.name,
          mimeType: material.type == 'pdf'
              ? 'application/pdf'
              : 'image/${_fileExtension(material.name, material.path) == 'png' ? 'png' : 'jpeg'}',
          path: material.path,
          bytesBase64: material.bytesBase64,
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

  Future<void> _deleteMaterial(GroupMaterial material) async {
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    await GroupsRepository.removeMaterial(_group.id, material.id, actorUsername);
    await _reload();
  }

  Future<void> _addStudent() async {
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    final controller = TextEditingController();
    String? error;

    final username = await showDialog<String>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add Student'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Student username',
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: Colors.red)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final value = controller.text.trim();
                  if (value.isEmpty) {
                    setState(() {
                      error = 'Username required';
                    });
                    return;
                  }

                  final exists = await AuthService.userExists(value);
                  if (!exists) {
                    setState(() {
                      error = 'User not found';
                    });
                    return;
                  }

                  if (!context.mounted) return;
                  Navigator.pop(context, value);
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );

    if (username == null || username.isEmpty) return;

    await GroupsRepository.addStudent(
      _group.id,
      username,
      actorUsername: actorUsername,
    );
    await _reload();
  }

  Future<void> _removeStudent(String username) async {
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    await GroupsRepository.removeStudent(_group.id, username, actorUsername);
    await _reload();
  }

  Future<void> _deleteGroup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text(
          'Delete "${_group.name}"? All announcements, materials, and tests will be lost.',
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
    if (confirm != true || !mounted) return;
    final actorUsername = context.read<AuthController>().username;
    if (actorUsername == null || actorUsername.isEmpty) return;
    await GroupsRepository.deleteGroup(_group.id, actorUsername);
    if (mounted) Navigator.of(context).pop();
  }

  bool _isImageMaterial(GroupMaterial material) {
    final extension = _fileExtension(material.name, material.path);
    return material.type == 'image' && _imageExtensions.contains(extension);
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

  Widget _buildMaterialPreview(GroupMaterial material) {
    final bytes = _decodeBytes(material.bytesBase64);
    if (_isImageMaterial(material) && bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          bytes,
          height: 96,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildMaterialIcon(material),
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
      child: _buildMaterialIcon(material),
    );
  }

  Widget _buildMaterialIcon(GroupMaterial material) {
    final isPdf = material.type == 'pdf';
    return Icon(
      isPdf ? Icons.picture_as_pdf : Icons.insert_drive_file_rounded,
      size: 40,
      color: isPdf ? Colors.red : Colors.blue,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isOwnerOrAdmin =
        auth.isAdmin || auth.username == _group.teacherUsername;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_group.name),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: Responsive.isCompactWidth(context),
            tabs: const [
              Tab(text: 'Announcements'),
              Tab(text: 'Materials'),
              Tab(text: 'Tests'),
              Tab(text: 'Members'),
            ],
          ),
          actions: [
            if (isOwnerOrAdmin)
              IconButton(
                icon: const Icon(Icons.person_add),
                onPressed: _addStudent,
                tooltip: 'Add student',
              ),
            if (isOwnerOrAdmin)
              IconButton(
                icon: const Icon(Icons.quiz),
                onPressed: _createTest,
                tooltip: 'Create test',
              ),
            if (isOwnerOrAdmin)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: _deleteGroup,
                tooltip: 'Delete group',
              ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildAnnouncementsTab(),
            _buildMaterialsTab(),
            _buildTestsTab(isOwnerOrAdmin),
            _buildMembersTab(isOwnerOrAdmin),
          ],
        ),
        floatingActionButton:
            isOwnerOrAdmin &&
                (_tabController.index == 0 ||
                    _tabController.index == 1 ||
                    _tabController.index == 2)
            ? FloatingActionButton(
                heroTag: null,
                onPressed: () {
                  if (_tabController.index == 0) {
                    _addAnnouncement();
                  } else if (_tabController.index == 1) {
                    _pickMaterial();
                  } else {
                    _createTest();
                  }
                },
                child: Icon(
                  _tabController.index == 0
                      ? Icons.campaign
                      : _tabController.index == 1
                      ? Icons.upload_file
                      : Icons.quiz,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildAnnouncementsTab() {
    if (_group.posts.isEmpty) {
      return const Center(
        child: Text(
          'No announcements yet.\nTeachers can post updates here.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _group.posts.length,
      itemBuilder: (_, index) {
        final p = _group.posts[index];
        return Card(
          child: ListTile(
            title: Text(p.content),
            subtitle: Text(p.createdAt.toLocal().toString()),
          ),
        );
      },
    );
  }

  Widget _buildMaterialsTab() {
    final auth = context.watch<AuthController>();
    final canDelete = auth.isAdmin || auth.username == _group.teacherUsername;

    if (_group.materials.isEmpty) {
      return const Center(
        child: Text(
          'No materials yet.\nTeachers can upload PDFs and images here.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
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
      itemCount: _group.materials.length,
      itemBuilder: (_, index) {
        final m = _group.materials[index];

        return InkWell(
          onTap: () => _openMaterial(m),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          m.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (canDelete)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => _deleteMaterial(m),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildMaterialPreview(m),
                  const Spacer(),
                  Text(
                    m.createdAt.toLocal().toString(),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTestsTab(bool canCreateTest) {
    final tests = _group.tests;

    if (tests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'No tests linked to this group yet.',
                textAlign: TextAlign.center,
              ),
              if (canCreateTest) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _createTest,
                  icon: const Icon(Icons.quiz),
                  label: const Text('Create Test'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tests.length,
      itemBuilder: (_, index) {
        final t = tests[index];
        return Card(
          child: ListTile(
            title: Text(t.title),
            subtitle: Text(t.createdAt.toLocal().toString()),
            trailing: const Icon(Icons.play_arrow),
            onTap: () async {
              final stored = await TestsRepository.getTestById(t.id);
              if (!mounted) return;
              if (stored == null) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Test not found')));
                return;
              }
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AdaptiveTestRunnerScreen(
                    test: stored,
                    groupId: _group.id,
                  ),
                ),
              );
              _reload();
            },
          ),
        );
      },
    );
  }

  Widget _buildMembersTab(bool isOwnerOrAdmin) {
    final students = _group.studentUsernames;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isOwnerOrAdmin)
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Join code (share with students)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    _group.joinCode,
                    style: const TextStyle(
                      fontSize: 24,
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (isOwnerOrAdmin) const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.person),
          title: Text(_group.teacherUsername),
          subtitle: const Text('Teacher'),
        ),
        const Divider(),
        if (students.isEmpty)
          const ListTile(title: Text('No students in this group yet.'))
        else
          ...students.map(
            (s) => ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(s),
              subtitle: const Text('Student'),
              trailing: isOwnerOrAdmin
                  ? IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      onPressed: () => _removeStudent(s),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}
