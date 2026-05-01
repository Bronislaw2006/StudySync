// notes_repository.dart
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class NoteFile {
  final String id;
  final String name;
  final String path;
  final String type;
  final String? bytesBase64;
  final DateTime createdAt;

  NoteFile({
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

  factory NoteFile.fromMap(Map<String, dynamic> map) => NoteFile(
        id: map['id'],
        name: map['name'],
        path: map['path'] ?? '',
        type: map['type'],
        bytesBase64: map['bytesBase64'] as String?,
        createdAt: DateTime.parse(map['createdAt']),
      );
}

class FolderNote {
  final String id;
  final String content;
  final DateTime createdAt;

  FolderNote({
    required this.id,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FolderNote.fromMap(Map<String, dynamic> map) => FolderNote(
        id: map['id'],
        content: map['content'],
        createdAt: DateTime.parse(map['createdAt']),
      );
}

class NotesFolder {
  final String id;
  final String name;
  final String ownerUsername;
  final DateTime createdAt;
  final List<NoteFile> files;
  final List<FolderNote> notes;

  NotesFolder({
    required this.id,
    required this.name,
    required this.ownerUsername,
    required this.createdAt,
    required this.files,
    required this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'ownerUsername': ownerUsername,
        'createdAt': createdAt.toIso8601String(),
        'files': files.map((e) => e.toMap()).toList(),
        'notes': notes.map((e) => e.toMap()).toList(),
      };

  factory NotesFolder.fromMap(Map<String, dynamic> map) => NotesFolder(
        id: map['id'],
        name: map['name'],
        ownerUsername: (map['ownerUsername'] as String?) ?? '',
        createdAt: DateTime.parse(map['createdAt']),
        files: ((map['files'] as List?) ?? const [])
            .map((e) => NoteFile.fromMap(e))
            .toList(),
        notes: ((map['notes'] as List?) ?? const [])
            .map((e) => FolderNote.fromMap(e))
            .toList(),
      );
}

class NotesRepository {
  static const _key = 'notes_folders_v3';

  static Future<List<NotesFolder>> getFolders({String? ownerUsername}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];

    late List<NotesFolder> folders;
    try {
      final decoded = json.decode(raw) as List;
      folders = decoded.map((e) => NotesFolder.fromMap(e)).toList();
    } catch (_) {
      return [];
    }

    if (ownerUsername == null || ownerUsername.isEmpty) {
      return folders;
    }

    final needsMigration = folders.any((f) => f.ownerUsername.isEmpty);
    if (needsMigration) {
      folders = folders
          .map(
            (folder) => folder.ownerUsername.isEmpty
                ? NotesFolder(
                    id: folder.id,
                    name: folder.name,
                    ownerUsername: ownerUsername,
                    createdAt: folder.createdAt,
                    files: folder.files,
                    notes: folder.notes,
                  )
                : folder,
          )
          .toList();
      await _save(folders);
    }

    return folders.where((f) => f.ownerUsername == ownerUsername).toList();
  }

  static Future<void> _save(List<NotesFolder> folders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      json.encode(folders.map((e) => e.toMap()).toList()),
    );
  }

  static Future<void> createFolder(NotesFolder folder) async {
    final folders = await getFolders();
    folders.add(folder);
    await _save(folders);
  }

  static Future<void> deleteFolder(String folderId, String ownerUsername) async {
    final folders = await getFolders();
    folders.removeWhere(
      (f) => f.id == folderId && f.ownerUsername == ownerUsername,
    );
    await _save(folders);
  }

  static Future<void> addFile(
    String folderId,
    String ownerUsername,
    NoteFile file,
  ) async {
    final folders = await getFolders();
    final folder = folders.firstWhere(
      (f) => f.id == folderId && f.ownerUsername == ownerUsername,
    );
    folder.files.add(file);
    await _save(folders);
  }

  static Future<void> deleteFile(
    String folderId,
    String ownerUsername,
    String fileId,
  ) async {
    final folders = await getFolders();
    final folder = folders.firstWhere(
      (f) => f.id == folderId && f.ownerUsername == ownerUsername,
    );
    folder.files.removeWhere((f) => f.id == fileId);
    await _save(folders);
  }

  static Future<void> addNote(
    String folderId,
    String ownerUsername,
    FolderNote note,
  ) async {
    final folders = await getFolders();
    final folder = folders.firstWhere(
      (f) => f.id == folderId && f.ownerUsername == ownerUsername,
    );
    folder.notes.add(note);
    await _save(folders);
  }

  static Future<void> deleteNote(
    String folderId,
    String ownerUsername,
    String noteId,
  ) async {
    final folders = await getFolders();
    final folder = folders.firstWhere(
      (f) => f.id == folderId && f.ownerUsername == ownerUsername,
    );
    folder.notes.removeWhere((n) => n.id == noteId);
    await _save(folders);
  }
}
