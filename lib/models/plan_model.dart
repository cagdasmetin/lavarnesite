import 'package:cloud_firestore/cloud_firestore.dart';

class PlanDrawing {
  final String id;
  final String projectId;
  final String name;
  final String fileUrl;
  final String revision;
  final DateTime uploadedAt;

  PlanDrawing({
    required this.id,
    required this.projectId,
    required this.name,
    required this.fileUrl,
    required this.revision,
    required this.uploadedAt,
  });

  factory PlanDrawing.fromFirestore(Map<String, dynamic> data, String id) {
    return PlanDrawing(
      id: id,
      projectId: data['projectId'] ?? '',
      name: data['name'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      revision: data['revision'] ?? 'R01',
      uploadedAt: (data['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'name': name,
      'fileUrl': fileUrl,
      'revision': revision,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}
