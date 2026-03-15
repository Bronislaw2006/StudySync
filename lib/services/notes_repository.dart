//notes_repository.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// =====================
/// FILE MODEL
/// =====================
class NoteFile {
  final String id;
  final String name;
  final String path;
  final String type; // pdf | image
  final DateTime createdAt;

  NoteFile({
    required this.id,
    required this.name,
    required this.path,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'path': path,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
      };

  factory NoteFile.fromMap(Map<String, dynamic> map) => NoteFile(
        id: map['id'],
        name: map['name'],
        path: map['path'],
        type: map['type'],
        createdAt: DateTime.parse(map['createdAt']),
      );
}

/// =====================
/// TEXT NOTE MODEL
/// =====================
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

/// =====================
/// FOLDER MODEL
/// =====================
class NotesFolder {
  final String id;
  final String name;
  final DateTime createdAt;
  final List<NoteFile> files;
  final List<FolderNote> notes;

  NotesFolder({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.files,
    required this.notes,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'files': files.map((e) => e.toMap()).toList(),
        'notes': notes.map((e) => e.toMap()).toList(),
      };

  factory NotesFolder.fromMap(Map<String, dynamic> map) => NotesFolder(
        id: map['id'],
        name: map['name'],
        createdAt: DateTime.parse(map['createdAt']),
        files: (map['files'] as List)
            .map((e) => NoteFile.fromMap(e))
            .toList(),
        notes: (map['notes'] as List)
            .map((e) => FolderNote.fromMap(e))
            .toList(),
      );
}

/// =====================
/// REPOSITORY
/// =====================
class NotesRepository {
  static const _key = 'notes_folders_v3';

  static Future<List<NotesFolder>> getFolders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final decoded = json.decode(raw) as List;
    return decoded.map((e) => NotesFolder.fromMap(e)).toList();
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

  static Future<void> deleteFolder(String folderId) async {
    final folders = await getFolders();
    folders.removeWhere((f) => f.id == folderId);
    await _save(folders);
  }

  // ================= FILES =================

  static Future<void> addFile(String folderId, NoteFile file) async {
    final folders = await getFolders();
    final folder = folders.firstWhere((f) => f.id == folderId);
    folder.files.add(file);
    await _save(folders);
  }

  /// ✅ THIS WAS MISSING (FIX)
  static Future<void> deleteFile(String folderId, String fileId) async {
    final folders = await getFolders();
    final folder = folders.firstWhere((f) => f.id == folderId);
    folder.files.removeWhere((f) => f.id == fileId);
    await _save(folders);
  }

  // ================= NOTES =================

  static Future<void> addNote(String folderId, FolderNote note) async {
    final folders = await getFolders();
    final folder = folders.firstWhere((f) => f.id == folderId);
    folder.notes.add(note);
    await _save(folders);
  }

  static Future<void> deleteNote(String folderId, String noteId) async {
    final folders = await getFolders();
    final folder = folders.firstWhere((f) => f.id == folderId);
    folder.notes.removeWhere((n) => n.id == noteId);
    await _save(folders);
  }
}