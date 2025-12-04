import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskPriority {
  low,
  medium,
  high,
  critical;

  String toFirestore() => name;

  static TaskPriority fromFirestore(String value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.medium,
    );
  }

  String get displayName {
    switch (this) {
      case TaskPriority.low:
        return 'Düşük';
      case TaskPriority.medium:
        return 'Orta';
      case TaskPriority.high:
        return 'Yüksek';
      case TaskPriority.critical:
        return 'Kritik';
    }
  }
}

enum TaskStatus {
  open,
  inProgress,
  completed,
  verified,
  closed;

  String toFirestore() => name;

  static TaskStatus fromFirestore(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.open,
    );
  }

  String get displayName {
    switch (this) {
      case TaskStatus.open:
        return 'Açık';
      case TaskStatus.inProgress:
        return 'Devam Ediyor';
      case TaskStatus.completed:
        return 'Tamamlandı';
      case TaskStatus.verified:
        return 'Doğrulandı';
      case TaskStatus.closed:
        return 'Kapatıldı';
    }
  }
}

class Task {
  final String id;
  final String projectId;
  final String? planId;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final String createdBy;
  final String? assigneeId;
  final DateTime createdAt;
  final DateTime? dueDate;
  final List<String> photoUrls;
  final String? location;
  final double? x;
  final double? y;

  Task({
    required this.id,
    required this.projectId,
    this.planId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdBy,
    this.assigneeId,
    required this.createdAt,
    this.dueDate,
    this.photoUrls = const [],
    this.location,
    this.x,
    this.y,
  });

  factory Task.fromFirestore(Map<String, dynamic> data, String id) {
    return Task(
      id: id,
      projectId: data['projectId'] ?? '',
      planId: data['planId'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      priority: TaskPriority.fromFirestore(data['priority'] ?? 'medium'),
      status: TaskStatus.fromFirestore(data['status'] ?? 'open'),
      createdBy: data['createdBy'] ?? '',
      assigneeId: data['assigneeId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      dueDate: data['dueDate'] != null ? (data['dueDate'] as Timestamp).toDate() : null,
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      location: data['location'],
      x: data['x']?.toDouble(),
      y: data['y']?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'planId': planId,
      'title': title,
      'description': description,
      'priority': priority.toFirestore(),
      'status': status.toFirestore(),
      'createdBy': createdBy,
      'assigneeId': assigneeId,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'photoUrls': photoUrls,
      'location': location,
      'x': x,
      'y': y,
    };
  }

  bool get hasPlanPin => planId != null && x != null && y != null;
}
