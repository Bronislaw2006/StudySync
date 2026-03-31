import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/auth_service.dart';
import '../../models/groups_model.dart';
import '../../services/groups_repository.dart';
import '../../services/tests_repository.dart';
import '../tests/adaptive_test_runner_screen.dart';
import '../tests/test_creator_screen.dart';

class GroupDetailsScreen extends StatefulWidget {
  final StudyGroup group;

  const GroupDetailsScreen({super.key, required this.group});

  @override
  State<GroupDetailsScreen> createState() =>
      _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen>
    with SingleTickerProviderStateMixin {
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
    final groups = await GroupsRepository.getGroups();
    try {
      final updated = groups.firstWhere((g) => g.id == _group.id);
      if (mounted) setState(() => _group = updated);
    } catch (_) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  Future<void> _addAnnouncement() async {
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
    );

    _reload();
  }

  Future<void> _createTest() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TestCreatorScreen(
          groupId: _group.id,
          groupName: _group.name,
        ),
      ),
    );
    if (ok == true) await _reload();
  }

  Future<void> _pickMaterial() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png'],
    );

    if (result == null) return;

    final file = result.files.single;
    if (file.path == null) return;

    await GroupsRepository.addMaterial(
      _group.id,
      GroupMaterial(
        id: const Uuid().v4(),
        name: file.name,
        path: file.path!,
        type: file.extension == 'pdf' ? 'pdf' : 'image',
        createdAt: DateTime.now(),
      ),
    );

    await _reload();
  }

  void _openMaterial(GroupMaterial material) {
    if (File(material.path).existsSync()) {
      OpenFile.open(material.path);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File not found')),
      );
    }
  }

  Future<void> _deleteMaterial(GroupMaterial material) async {
    await GroupsRepository.removeMaterial(
      _group.id,
      material.id,
    );
    await _reload();
  }

  Future<void> _addStudent() async {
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
                  Text(
                    error!,
                    style: const TextStyle(color: Colors.red),
                  ),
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

                  final exists =
                      await AuthService.userExists(value);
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

    await GroupsRepository.addStudent(_group.id, username);
    await _reload();
  }

  Future<void> _removeStudent(String username) async {
    await GroupsRepository.removeStudent(_group.id, username);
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
    await GroupsRepository.deleteGroup(_group.id);
    if (mounted) Navigator.of(context).pop();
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
            _buildTestsTab(),
            _buildMembersTab(isOwnerOrAdmin),
          ],
        ),
        floatingActionButton: isOwnerOrAdmin &&
                (_tabController.index == 0 || _tabController.index == 1)
            ? FloatingActionButton(
                heroTag: null,
                onPressed: () {
                  if (_tabController.index == 0) {
                    _addAnnouncement();
                  } else {
                    _pickMaterial();
                  }
                },
                child: Icon(
                  _tabController.index == 0
                      ? Icons.campaign
                      : Icons.upload_file,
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
    final canDelete =
        auth.isAdmin || auth.username == _group.teacherUsername;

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
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
      ),
      itemCount: _group.materials.length,
      itemBuilder: (_, index) {
        final m = _group.materials[index];
        final isPdf = m.type == 'pdf';

        return InkWell(
          onTap: () => _openMaterial(m),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        isPdf
                            ? Icons.picture_as_pdf
                            : Icons.image,
                        size: 32,
                        color: isPdf ? Colors.red : Colors.blue,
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
                  Text(
                    m.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Text(
                    m.createdAt.toLocal().toString(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTestsTab() {
    final tests = _group.tests;

    if (tests.isEmpty) {
      return const Center(
        child: Text(
          'No tests linked to this group yet.',
          textAlign: TextAlign.center,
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
              final stored =
                  await TestsRepository.getTestById(t.id);
              if (!mounted) return;
              if (stored == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Test not found'),
                  ),
                );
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
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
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
          const ListTile(
            title: Text('No students in this group yet.'),
          )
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

