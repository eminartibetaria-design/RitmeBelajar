import '../../courses/models/course_model.dart';

class ScheduleModel {
  final String id;
  final String userId;
  final String courseId;
  final int dayOfWeek; // 1: Senin .. 7: Minggu
  final String startTime; // "HH:mm"
  final int durationMinutes;
  final String? activityNotes;
  final String? specificDate;
  final CourseModel? course;

  ScheduleModel({
    required this.id,
    required this.userId,
    required this.courseId,
    required this.dayOfWeek,
    required this.startTime,
    this.durationMinutes = 60,
    this.activityNotes,
    this.specificDate,
    this.course,
  });

  // Menghitung waktu selesai berdasarkan waktu mulai dan durasi
  String get endTime {
    try {
      final parts = startTime.split(':');
      final startHour = int.parse(parts[0]);
      final startMin = int.parse(parts[1]);
      final totalStartMin = startHour * 60 + startMin;
      final totalEndMin = totalStartMin + durationMinutes;
      final endHour = (totalEndMin ~/ 60) % 24;
      final endMin = totalEndMin % 60;
      return '${endHour.toString().padLeft(2, '0')}:${endMin.toString().padLeft(2, '0')}';
    } catch (_) {
      return startTime;
    }
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      courseId: json['course_id'] as String,
      dayOfWeek: json['day_of_week'] as int,
      startTime: (json['start_time'] as String).substring(0, 5),
      durationMinutes: json['duration_minutes'] as int? ?? 60,
      activityNotes: json['activity_notes'] as String?,
      specificDate: json['specific_date'] as String?,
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
