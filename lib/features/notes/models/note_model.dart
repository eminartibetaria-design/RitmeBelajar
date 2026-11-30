import '../../courses/models/course_model.dart';

class NoteModel {
  final String id;
  final String userId;
  final String courseId;
  final String title;
  final String content;
  final DateTime updatedAt;
  final CourseModel? course;

  NoteModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.course,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      courseId: json['course_id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      updatedAt: DateTime.parse(json['updated_at'] as String),
      course: json['courses'] != null
          ? CourseModel.fromJson(json['courses'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'title': title,
      'content': content,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
