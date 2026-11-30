import '../../courses/models/course_model.dart';

class TaskModel {
  final String id;
  final String userId;
  final String courseId;
  final String title;
  final String? description;
  final DateTime deadline;
  final String priority; // 'rendah', 'sedang', 'tinggi'
  final String status; // 'belum', 'sedang', 'selesai'
  final DateTime createdAt;
  final CourseModel? course; // Opsional ter-join dari courses

  TaskModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.title,
    this.description,
    required this.deadline,
    this.priority = 'sedang',
    this.status = 'belum',
    required this.createdAt,
    this.course,
  });

  bool get isCompleted => status == 'selesai';

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      courseId: json['course_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      deadline: DateTime.parse(json['deadline'] as String),
      priority: json['priority'] as String? ?? 'sedang',
      status: json['status'] as String? ?? 'belum',
      createdAt: DateTime.parse(json['created_at'] as String),
      course: json['courses'] != null
          ? CourseModel.fromJson(json['courses'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'priority': priority,
      'status': status,
    };
  }
}
