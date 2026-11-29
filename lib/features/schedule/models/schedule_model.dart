import '../courses/models/course_model.dart';

class ScheduleModel {
  final String id;
  final String userId;
  final String courseId;
  final int dayOfWeek; // 1: Senin .. 7: Minggu
  final String startTime; // "HH:mm"
  final int durationMinutes;
  final CourseModel? course;

  ScheduleModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.dayOfWeek,
    required this.startTime,
    this.durationMinutes = 60,
    this.course,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      courseId: json['course_id'] as String,
      dayOfWeek: json['day_of_week'] as int,
      startTime: (json['start_time'] as String).substring(0, 5),
      durationMinutes: json['duration_minutes'] as int? ?? 60,
      course: json['courses'] != null
          ? CourseModel.fromJson(json['courses'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'duration_minutes': durationMinutes,
    };
  }
}
