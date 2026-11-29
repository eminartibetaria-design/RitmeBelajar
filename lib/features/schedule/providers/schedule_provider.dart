import 'package:flutter/material.dart';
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
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      await _client.from('study_schedules').insert({
        'user_id': user.id,
        'course_id': courseId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'duration_minutes': durationMinutes,
      });

      await fetchSchedules();
      return true;
    } catch (e) {
      debugPrint('Error addSchedule: $e');
      return false;
    }
  }

  Future<bool> deleteSchedule(String id) async {
    try {
      await _client.from('study_schedules').delete().eq('id', id);
      _schedules.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleteSchedule: $e');
      return false;
    }
  }
}
