import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/groups_model.dart';
import '../core/auth/auth_controller.dart';

class GroupsRepository {
  static const _key = 'study_groups_v2';

  static bool _canManageGroup(StudyGroup group, String actorUsername) {
    return actorUsername == group.teacherUsername || actorUsername == 'admin';
  }

  static Future<List<StudyGroup>> getGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    try {
      final decoded = json.decode(raw) as List;
      return decoded
          .map((e) => StudyGroup.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _save(List<StudyGroup> groups) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(groups.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> createGroup(StudyGroup group) async {
    final groups = await getGroups();
    groups.add(group);
    await _save(groups);
  }

  static Future<void> deleteGroup(String groupId, String actorUsername) async {
    final groups = await getGroups();
    groups.removeWhere(
      (g) => g.id == groupId && _canManageGroup(g, actorUsername),
    );
    await _save(groups);
  }

  static Future<void> addStudent(
    String groupId,
    String username, {
    String? actorUsername,
  }) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (actorUsername != null && !_canManageGroup(group, actorUsername)) {
        return;
      }
      if (!group.studentUsernames.contains(username)) {
        group.studentUsernames.add(username);
        await _save(groups);
      }
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> removeStudent(
    String groupId,
    String username,
    String actorUsername,
  ) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.studentUsernames.remove(username);
      await _save(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> addPost(
    String groupId,
    GroupPost post,
    String actorUsername,
  ) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.posts.add(post);
      await _save(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> addTest(
    String groupId,
    GroupTest test,
    String actorUsername,
  ) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.tests.add(test);
      await _save(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> addMaterial(
    String groupId,
    GroupMaterial material,
    String actorUsername,
  ) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.materials.add(material);
      await _save(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> removeMaterial(
    String groupId,
    String materialId,
    String actorUsername,
  ) async {
    final groups = await getGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.materials.removeWhere((m) => m.id == materialId);
      await _save(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<StudyGroup?> getGroupByJoinCode(
      String joinCode) async {
    final groups = await getGroups();
    try {
      return groups.firstWhere(
        (g) => g.joinCode.toUpperCase() == joinCode.toUpperCase().trim(),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> joinGroupByCode(
      String joinCode, String username) async {
    final group = await getGroupByJoinCode(joinCode);
    if (group == null) return false;
    if (group.studentUsernames.contains(username)) return true;
    await addStudent(group.id, username);
    return true;
  }

  static Future<List<GroupAnnouncementItem>>
      getAnnouncementsForUser(
    String username,
    UserRole? role,
  ) async {
    final groups = await getGroups();

    Iterable<StudyGroup> scoped;
    if (role == UserRole.admin) {
      scoped = groups;
    } else if (role == UserRole.teacher) {
      scoped =
          groups.where((g) => g.teacherUsername == username);
    } else {
      scoped = groups.where(
        (g) => g.studentUsernames.contains(username),
      );
    }

    final items = <GroupAnnouncementItem>[];
    for (final g in scoped) {
      for (final p in g.posts) {
        items.add(
          GroupAnnouncementItem(
            groupId: g.id,
            groupName: g.name,
            post: p,
          ),
        );
      }
    }

    items.sort(
      (a, b) =>
          b.post.createdAt.compareTo(a.post.createdAt),
    );
    return items;
  }
}
