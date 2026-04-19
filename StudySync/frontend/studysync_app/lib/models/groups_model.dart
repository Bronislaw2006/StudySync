class GroupPost {
  final String id;
  final String content;
  final DateTime createdAt;

  GroupPost({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GroupPost.fromMap(Map<String, dynamic> map) {
    return GroupPost(
      id: map['id'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class GroupTest {
  final String id;
  final String title;
  final DateTime createdAt;

  GroupTest({
    required this.id,
    required this.title,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GroupTest.fromMap(Map<String, dynamic> map) {
    return GroupTest(
      id: map['id'],
      title: map['title'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class GroupMaterial {
  final String id;
  final String name;
  final String path;
  final String type; // pdf | image
  final String? bytesBase64;
  final DateTime createdAt;

  GroupMaterial({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    this.bytesBase64,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'path': path,
        'type': type,
        'bytesBase64': bytesBase64,
        'createdAt': createdAt.toIso8601String(),
      };

  factory GroupMaterial.fromMap(Map<String, dynamic> map) {
    return GroupMaterial(
      id: map['id'],
      name: map['name'],
      path: map['path'] ?? '',
      type: map['type'],
      bytesBase64: map['bytesBase64'] as String?,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class StudyGroup {
  final String id;
  final String name;
  final String teacherUsername;
  final List<String> studentUsernames;
  final List<GroupPost> posts;
  final List<GroupTest> tests;
  final List<GroupMaterial> materials;
  final DateTime createdAt;
  final String joinCode;

  StudyGroup({
    required this.id,
    required this.name,
    required this.teacherUsername,
    required this.studentUsernames,
    required this.posts,
    required this.tests,
    required this.materials,
    required this.createdAt,
    required this.joinCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'teacherUsername': teacherUsername,
      'studentUsernames': studentUsernames,
      'posts': posts.map((e) => e.toMap()).toList(),
      'tests': tests.map((e) => e.toMap()).toList(),
      'materials': materials.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'joinCode': joinCode,
    };
  }

  factory StudyGroup.fromMap(Map<String, dynamic> map) {
    final postsRaw = map['posts'];
    final testsRaw = map['tests'];
    final materialsRaw = map['materials'];

    return StudyGroup(
      id: map['id'],
      name: map['name'],
      teacherUsername: map['teacherUsername'],
      studentUsernames:
          List<String>.from(map['studentUsernames'] ?? const []),
      posts: postsRaw is List
          ? postsRaw.map((e) => GroupPost.fromMap(e)).toList()
          : <GroupPost>[],
      tests: testsRaw is List
          ? testsRaw.map((e) => GroupTest.fromMap(e)).toList()
          : <GroupTest>[],
      materials: materialsRaw is List
          ? materialsRaw
              .map((e) => GroupMaterial.fromMap(e))
              .toList()
          : <GroupMaterial>[],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      joinCode: (map['joinCode'] as String?) ??
          ((map['id'] as String?)?.substring(0, 6).toUpperCase() ?? 'JOIN00'),
    );
  }
}

class GroupAnnouncementItem {
  final String groupId;
  final String groupName;
  final GroupPost post;

  GroupAnnouncementItem({
    required this.groupId,
    required this.groupName,
    required this.post,
  });
}

