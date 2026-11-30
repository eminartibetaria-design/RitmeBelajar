import '../../courses/models/course_model.dart';

class StudySessionModel {
  final String id;
  final String userId;
  final String courseId;
  final int durationMinutes;
  final DateTime completedAt;
  final CourseModel? course;

  StudySessionModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.durationMinutes,
    required this.completedAt,
    this.course,
  });

  factory StudySessionModel.fromJson(Map<String, dynamic> json) {
    return StudySessionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      courseId: json['course_id'] as String,
      durationMinutes: json['duration_minutes'] as int,
      completedAt: DateTime.parse(json['completed_at'] as String),
      course: json['courses'] != null
          ? CourseModel.fromJson(json['courses'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'duration_minutes': durationMinutes,
      'completed_at': completedAt.toIso8601String(),
    };
  }
}
