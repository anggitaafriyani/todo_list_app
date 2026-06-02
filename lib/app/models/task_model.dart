import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  String? id;
  String title;
  String description;
  DateTime deadline;
  String priority;
  String status;
  String category;
  DateTime? reminder;
  DateTime createdAt;
  String userId;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.priority,
    required this.status,
    required this.category,
    this.reminder,
    required this.createdAt,
    required this.userId,
  });

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? deadline,
    String? priority,
    String? status,
    String? category,
    DateTime? reminder,
    DateTime? createdAt,
    String? userId,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      reminder: reminder ?? this.reminder,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
    );
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String docId) {
    return TaskModel(
      id: docId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      deadline: (map['deadline'] as Timestamp).toDate(),
      priority: map['priority'] ?? 'low',
      status: map['status'] ?? 'pending',
      category: map['category'] ?? 'Personal',
      reminder: map['reminder'] != null
          ? (map['reminder'] as Timestamp).toDate()
          : null,
      createdAt: (map['created_at'] as Timestamp).toDate(),
      userId: map['user_id'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'deadline': Timestamp.fromDate(deadline),
      'priority': priority,
      'status': status,
      'category': category,
      'reminder': reminder != null ? Timestamp.fromDate(reminder!) : null,
      'created_at': Timestamp.fromDate(createdAt),
      'user_id': userId,
    };
  }
}
