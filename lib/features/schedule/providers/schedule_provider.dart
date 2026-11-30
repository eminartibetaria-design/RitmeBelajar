import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/schedule_model.dart';

class ScheduleProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  List<ScheduleModel> _schedules = [];
  bool _isLoading = false;

  List<ScheduleModel> get schedules => _schedules;
  bool get isLoading => _isLoading;

  List<ScheduleModel> getSchedulesForDay(int dayOfWeek) {
    return _schedules.where((s) => s.dayOfWeek == dayOfWeek).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  Future<void> fetchSchedules() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _client
          .from('study_schedules')
          .select('*, courses(*)')
          .eq('user_id', user.id)
          .order('day_of_week')
          .order('start_time');

      _schedules = (res as List).map((e) => ScheduleModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetchSchedules: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addSchedule({
    required String courseId,
    required int dayOfWeek,
    required String startTime,
    required int durationMinutes,
    String? activityNotes,
    String? specificDate,
    String courseName = 'Belajar Mandiri',
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      final insertData = {
        'user_id': user.id,
        'course_id': courseId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'duration_minutes': durationMinutes,
      };

      final res = await _client.from('study_schedules').insert(insertData).select().single();
      final scheduleId = res['id'] as String;

      // Jadwalkan pengingat notifikasi 15 menit sebelum waktu belajar
      _scheduleReminder(scheduleId, dayOfWeek, startTime, courseName);

      await fetchSchedules();
      return true;
    } catch (e) {
      debugPrint('Error addSchedule: $e');
      return false;
    }
  }

  Future<bool> editSchedule({
    required String id,
    required String courseId,
    required int dayOfWeek,
    required String startTime,
    required int durationMinutes,
    String? activityNotes,
    String? specificDate,
    String courseName = 'Belajar Mandiri',
  }) async {
    try {
      await _client.from('study_schedules').update({
        'course_id': courseId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'duration_minutes': durationMinutes,
      }).eq('id', id);

      // Batalkan notifikasi lama dan jadwalkan yang baru
      await NotificationService.instance.cancelNotification(id.hashCode);
      _scheduleReminder(id, dayOfWeek, startTime, courseName);

      await fetchSchedules();
      return true;
    } catch (e) {
      debugPrint('Error editSchedule: $e');
      return false;
    }
  }

  Future<bool> deleteSchedule(String id) async {
    try {
      await _client.from('study_schedules').delete().eq('id', id);
      await NotificationService.instance.cancelNotification(id.hashCode);
      _schedules.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleteSchedule: $e');
      return false;
    }
  }

  void _scheduleReminder(String scheduleId, int dayOfWeek, String startTime, String courseName) {
    try {
      final parts = startTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final now = DateTime.now();
      int daysUntilTarget = (dayOfWeek - now.weekday) % 7;
      if (daysUntilTarget < 0) daysUntilTarget += 7;

      var targetDate = DateTime(now.year, now.month, now.day + daysUntilTarget, hour, minute);
      // Jika target waktu hari ini sudah lewat, jadwalkan untuk minggu depan
      if (targetDate.isBefore(now)) {
        targetDate = targetDate.add(const Duration(days: 7));
      }

      // Pengingat 15 menit sebelumnya
      final reminderDate = targetDate.subtract(const Duration(minutes: 15));
      if (reminderDate.isAfter(now)) {
        NotificationService.instance.scheduleNotification(
          id: scheduleId.hashCode,
          title: 'Pengingat Jadwal Belajar: $courseName 📚',
          body: 'Sesi belajar dimulai dalam 15 menit (pukul $startTime WIB). Siapkan materi dan semangatmu!',
          scheduledDate: reminderDate,
        );
      }
    } catch (e) {
      debugPrint('Error _scheduleReminder: $e');
    }
  }
}
