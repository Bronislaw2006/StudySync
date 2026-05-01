import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/auth/auth_controller.dart';
import '../models/groups_model.dart';
import 'firebase_service.dart';

class GroupsRepository {
  static const _key = 'study_groups_v2';
  static const _migratedKey = 'study_groups_v2_migrated';
  static const _firebaseTimeout = Duration(seconds: 3);

  static bool _canManageGroup(StudyGroup group, String actorUsername) {
    return actorUsername == group.teacherUsername || actorUsername == 'admin';
  }

  static Future<T> _withFirebaseTimeout<T>(Future<T> Function() action) {
    return action().timeout(_firebaseTimeout);
  }

  static Future<List<StudyGroup>> getGroups() async {
    if (FirebaseService.isAvailable) {
      try {
        return await _withFirebaseTimeout(() async {
          await _migrateLegacyGroupsIfNeeded();
          final remoteGroups = await FirebaseService.getAllGroups();
          final groups = _mergeGroups(await _getLocalGroups(), remoteGroups);
          groups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          await _saveLocal(groups);
          return groups;
        });
      } catch (_) {
        return _getLocalGroups();
      }
    }

    return _getLocalGroups();
  }

  static Future<void> createGroup(StudyGroup group) async {
    final normalized = _normalizedGroup(group);
    if (FirebaseService.isAvailable) {
      try {
        await _withFirebaseTimeout(() async {
          await _migrateLegacyGroupsIfNeeded();
          await FirebaseService.createGroup(normalized);
        });
      } catch (_) {
        // Keep the app usable locally if Firestore is unavailable.
      }
    }

    final groups = await _getLocalGroups();
    _upsertLocalGroup(groups, normalized);
    await _saveLocal(groups);
  }

  static Future<void> deleteGroup(String groupId, String actorUsername) async {
    if (FirebaseService.isAvailable) {
      try {
        final group = await FirebaseService.getGroupById(groupId);
        if (group != null && _canManageGroup(group, actorUsername)) {
          await FirebaseService.deleteGroup(groupId);
        }
      } catch (_) {
        // Fall through to local deletion.
      }
    }

    final groups = await _getLocalGroups();
    groups.removeWhere(
      (g) => g.id == groupId && _canManageGroup(g, actorUsername),
    );
    await _saveLocal(groups);
  }

  static Future<void> addStudent(
    String groupId,
    String username, {
    String? actorUsername,
  }) async {
    if (FirebaseService.isAvailable) {
      try {
        final group = await FirebaseService.getGroupById(groupId);
        if (group == null) {
          return;
        }
        if (actorUsername != null && !_canManageGroup(group, actorUsername)) {
          return;
        }
        if (!group.studentUsernames.contains(username)) {
          group.studentUsernames.add(username);
          await FirebaseService.updateGroup(group);
        }
      } catch (_) {
        // Fall through to local update.
      }
    }

    final groups = await _getLocalGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (actorUsername != null && !_canManageGroup(group, actorUsername)) {
        return;
      }
      if (!group.studentUsernames.contains(username)) {
        group.studentUsernames.add(username);
        await _saveLocal(groups);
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
    if (FirebaseService.isAvailable) {
      try {
        final group = await FirebaseService.getGroupById(groupId);
        if (group == null || !_canManageGroup(group, actorUsername)) {
          return;
        }
        group.studentUsernames.remove(username);
        await FirebaseService.updateGroup(group);
      } catch (_) {
        // Fall through to local update.
      }
    }

    final groups = await _getLocalGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      group.studentUsernames.remove(username);
      await _saveLocal(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static Future<void> addPost(
    String groupId,
    GroupPost post,
    String actorUsername,
  ) async {
    await _updateGroup(
      groupId,
      actorUsername,
      (group) => group.posts.add(post),
    );
  }

  static Future<void> addTest(
    String groupId,
    GroupTest test,
    String actorUsername,
  ) async {
    await _updateGroup(
      groupId,
      actorUsername,
      (group) {
        if (!group.tests.any((existing) => existing.id == test.id)) {
          group.tests.add(test);
        }
      },
    );
  }

  static Future<void> addMaterial(
    String groupId,
    GroupMaterial material,
    String actorUsername,
  ) async {
    await _updateGroup(
      groupId,
      actorUsername,
      (group) => group.materials.add(material),
    );
  }

  static Future<void> removeMaterial(
    String groupId,
    String materialId,
    String actorUsername,
  ) async {
    await _updateGroup(
      groupId,
      actorUsername,
      (group) => group.materials.removeWhere((m) => m.id == materialId),
    );
  }

  static Future<StudyGroup?> getGroupByJoinCode(String joinCode) async {
    final normalized = joinCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      return null;
    }

    if (FirebaseService.isAvailable) {
      try {
        final group = await _withFirebaseTimeout(() async {
          await _migrateLegacyGroupsIfNeeded();
          return FirebaseService.getGroupByJoinCode(normalized);
        });
        if (group != null) {
          return group;
        }
      } catch (_) {
        // Fall through to local lookup.
      }
    }

    final groups = await _getLocalGroups();
    try {
      return groups.firstWhere(
        (g) => g.joinCode.toUpperCase() == normalized,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<bool> joinGroupByCode(String joinCode, String username) async {
    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty) {
      return false;
    }

    final group = await getGroupByJoinCode(joinCode);
    if (group == null) {
      return false;
    }
    if (group.studentUsernames.contains(normalizedUsername)) {
      return true;
    }
    await addStudent(group.id, normalizedUsername);
    return true;
  }

  static Future<List<GroupAnnouncementItem>> getAnnouncementsForUser(
    String username,
    UserRole? role,
  ) async {
    final groups = await getGroups();

    Iterable<StudyGroup> scoped;
    if (role == UserRole.admin) {
      scoped = groups;
    } else if (role == UserRole.teacher) {
      scoped = groups.where((g) => g.teacherUsername == username);
    } else {
      scoped = groups.where((g) => g.studentUsernames.contains(username));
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

    items.sort((a, b) => b.post.createdAt.compareTo(a.post.createdAt));
    return items;
  }

  static Future<void> _updateGroup(
    String groupId,
    String actorUsername,
    void Function(StudyGroup group) mutate,
  ) async {
    if (FirebaseService.isAvailable) {
      try {
        final group = await FirebaseService.getGroupById(groupId);
        if (group == null || !_canManageGroup(group, actorUsername)) {
          return;
        }
        mutate(group);
        await FirebaseService.updateGroup(group);
      } catch (_) {
        // Fall through to local update.
      }
    }

    final groups = await _getLocalGroups();
    try {
      final group = groups.firstWhere((g) => g.id == groupId);
      if (!_canManageGroup(group, actorUsername)) {
        return;
      }
      mutate(group);
      await _saveLocal(groups);
    } catch (_) {
      // Group not found, silently fail
    }
  }

  static StudyGroup _normalizedGroup(StudyGroup group) {
    return StudyGroup(
      id: group.id,
      name: group.name,
      teacherUsername: group.teacherUsername,
      studentUsernames: List<String>.from(group.studentUsernames),
      posts: List<GroupPost>.from(group.posts),
      tests: List<GroupTest>.from(group.tests),
      materials: List<GroupMaterial>.from(group.materials),
      createdAt: group.createdAt,
      joinCode: group.joinCode.trim().toUpperCase(),
    );
  }

  static Future<List<StudyGroup>> _getLocalGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      return [];
    }

    try {
      final decoded = json.decode(raw) as List;
      final groups = decoded
          .map((e) => StudyGroup.fromMap(e as Map<String, dynamic>))
          .toList();
      groups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return groups;
    } catch (_) {
      return [];
    }
  }

  static void _upsertLocalGroup(List<StudyGroup> groups, StudyGroup group) {
    final index = groups.indexWhere((existing) => existing.id == group.id);
    if (index >= 0) {
      groups[index] = group;
    } else {
      groups.add(group);
    }
  }

  static List<StudyGroup> _mergeGroups(
    List<StudyGroup> localGroups,
    List<StudyGroup> remoteGroups,
  ) {
    final merged = <String, StudyGroup>{
      for (final group in localGroups) group.id: group,
    };
    for (final group in remoteGroups) {
      merged[group.id] = group;
    }
    return merged.values.toList();
  }

  static Future<void> _saveLocal(List<StudyGroup> groups) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(groups.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> _migrateLegacyGroupsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_migratedKey) == true) {
      return;
    }

    final legacyGroups = await _getLocalGroups();
    for (final group in legacyGroups) {
      final existing = await FirebaseService.getGroupById(group.id);
      if (existing == null) {
        await FirebaseService.createGroup(_normalizedGroup(group));
      }
    }

    await prefs.setBool(_migratedKey, true);
  }
}
