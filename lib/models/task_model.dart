// lib/models/task_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskStatus { pending, completed }

class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.status = TaskStatus.pending,
    required this.createdAt,
  });

  bool get isCompleted => status == TaskStatus.completed;

  bool get isOverdue =>
      !isCompleted && dueDate.isBefore(DateTime.now());

  bool get isDueToday {
    final now = DateTime.now();
    return dueDate.year == now.year &&
        dueDate.month == now.month &&
        dueDate.day == now.day;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    return TaskModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueDate: (map['dueDate'] as Timestamp).toDate(),
      status: (map['status'] as String?) == 'completed'
          ? TaskStatus.completed
          : TaskStatus.pending,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title.trim(),
      'description': description.trim(),
      'dueDate': Timestamp.fromDate(dueDate),
      'status': status == TaskStatus.completed ? 'completed' : 'pending',
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}


class QuoteModel {
  final String content;
  final String author;

  QuoteModel({required this.content, required this.author});

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      content: json['content'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown',
    );
  }

  static QuoteModel get fallback => QuoteModel(
        content: 'The secret of getting ahead is getting started.',
        author: 'Mark Twain',
      );
}
