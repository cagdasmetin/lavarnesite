import 'package:cloud_firestore/cloud_firestore.dart';

enum DocumentVisibility {
  public,
  private;

  String toFirestore() => name;

  static DocumentVisibility fromFirestore(String value) {
    return DocumentVisibility.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DocumentVisibility.private,
    );
  }
}

class DocumentFile {
  final String id;
  final String? projectId;
  final String title;
  final String content;
  final DocumentVisibility visibility;
  final String createdBy;
  final DateTime createdAt;
  final DateTime lastEditedAt;
  final List<String> imageUrls;

  DocumentFile({
    required this.id,
    this.projectId,
    required this.title,
    required this.content,
    required this.visibility,
    required this.createdBy,
    required this.createdAt,
    required this.lastEditedAt,
    this.imageUrls = const [],
  });

  factory DocumentFile.fromFirestore(Map<String, dynamic> data, String id) {
    return DocumentFile(
      id: id,
      projectId: data['projectId'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      visibility: DocumentVisibility.fromFirestore(data['visibility'] ?? 'private'),
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastEditedAt: (data['lastEditedAt'] as Timestamp).toDate(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'title': title,
      'content': content,
      'visibility': visibility.toFirestore(),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastEditedAt': Timestamp.fromDate(lastEditedAt),
      'imageUrls': imageUrls,
    };
  }
}
