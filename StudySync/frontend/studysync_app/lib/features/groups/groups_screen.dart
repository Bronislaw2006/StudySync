import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/auth/auth_controller.dart';
import '../../models/groups_model.dart';
import '../../services/groups_repository.dart';
import 'group_details_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  List<StudyGroup> _groups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // It's good practice to ensure loading is true if refreshing
    if (!_loading && mounted) setState(() => _loading = true);

    try {
      final groups = await GroupsRepository.getGroups();

      if (mounted) {
        setState(() {
          _groups = groups;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load groups')),
        );
      }
    }
  }

  Future<void> _joinByCode() async {
    final controller = TextEditingController();

    final code = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Join Group'),
        content: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'Enter 6-letter join code',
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
            child: const Text('Join'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (code == null || code.isEmpty) return;
    if (!mounted) return;

    final auth = context.read<AuthController>();
    var ok = false;
    try {
      ok = await GroupsRepository.joinGroupByCode(
        code,
        auth.username ?? '',
      );
    } catch (_) {
      ok = false;
    }

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Joined group successfully!')),
      );
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or expired join code')),
      );
    }
  }

  Future<void> _createGroup() async {
    final controller = TextEditingController();
    final auth = context.read<AuthController>();

    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Create Group'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter group name',
          ),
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

    final teacherUsername = auth.username;
    if (name == null || name.isEmpty || teacherUsername == null || teacherUsername.isEmpty) {
      return;
    }

    final id = const Uuid().v4();
    try {
      await GroupsRepository.createGroup(
        StudyGroup(
          id: id,
          name: name,
          teacherUsername: teacherUsername,
          studentUsernames: [],
          posts: [],
          tests: [],
          materials: [],
          createdAt: DateTime.now(),
          joinCode: id.substring(0, 6).toUpperCase(),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not create group')),
        );
      }
    }

    _load();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    // Logic for filtering groups
    List<StudyGroup> visibleGroups;
    if (auth.isAdmin) {
      visibleGroups = _groups;
    } else if (auth.isTeacher) {
      visibleGroups = _groups.where((g) => g.teacherUsername == auth.username).toList();
    } else {
      visibleGroups = _groups.where((g) => g.studentUsernames.contains(auth.username)).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : visibleGroups.isEmpty
              ? Center(
                  child: Text(
                    auth.isTeacher
                        ? 'No groups created yet.\nCreate one using + button.'
                        : auth.isStudent
                            ? 'You are not added to any group yet.'
                            : 'No groups available.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: visibleGroups.length,
                  itemBuilder: (_, i) {
                    final g = visibleGroups[i];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(g.name),
                        subtitle: Text(
                          'Teacher: ${g.teacherUsername}',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupDetailsScreen(group: g),
                            ),
                          );
                          // Refresh data when coming back in case changes were made
                          _load();
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: (auth.isTeacher || auth.isAdmin)
          ? FloatingActionButton(
              heroTag: null,
              onPressed: _createGroup,
              child: const Icon(Icons.add),
            )
          : auth.isStudent
              ? FloatingActionButton.extended(
                  heroTag: null,
                  onPressed: _joinByCode,
                  icon: const Icon(Icons.group_add),
                  label: const Text('Join group'),
                )
              : null,
    );
  }
}
