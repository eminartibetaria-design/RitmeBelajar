import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;
  String _selectedFilter = 'semua'; // 'semua', 'belum', 'selesai'

  List<TaskModel> get tasks {
    if (_selectedFilter == 'belum') {
      return _tasks.where((t) => t.status != 'selesai').toList();
    } else if (_selectedFilter == 'selesai') {
      return _tasks.where((t) => t.status == 'selesai').toList();
    }
    return _tasks;
  }

  List<TaskModel> get allTasks => _tasks;
  bool get isLoading => _isLoading;
  String get selectedFilter => _selectedFilter;

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> fetchTasks() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _client
          .from('tasks')
          .select('*, courses(*)')
          .eq('user_id', user.id)
          .order('deadline', ascending: true);

      _tasks = (res as List).map((e) => TaskModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetchTasks: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addTask({
    required String courseId,
    required String title,
    String? description,
    required DateTime deadline,
    required String priority,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      final res = await _client.from('tasks').insert({
        'user_id': user.id,
        'course_id': courseId,
        'title': title,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'priority': priority,
        'status': 'belum',
      }).select().single();

      // Jadwalkan notifikasi H-1 jam 19:00
      final reminderTime = deadline.subtract(const Duration(days: 1)).copyWith(hour: 19, minute: 0);
      final notifId = res['id'].hashCode;
      await NotificationService.instance.scheduleNotification(
        id: notifId,
        title: 'Pengingat Deadline Besok! ⏰',
        body: 'Tugas "$title" harus dikumpulkan besok. Yuk selesaikan sekarang!',
        scheduledDate: reminderTime,
      );

      await fetchTasks();
      return true;
    } catch (e) {
      debugPrint('Error addTask: $e');
      return false;
    }
  }

  Future<bool> toggleTaskStatus(TaskModel task) async {
    final newStatus = task.status == 'selesai' ? 'belum' : 'selesai';
    try {
      await _client.from('tasks').update({
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', task.id);

      await fetchTasks();
      return true;
    } catch (e) {
      debugPrint('Error toggleTaskStatus: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String id) async {
    try {
      await _client.from('tasks').delete().eq('id', id);
      await NotificationService.instance.cancelNotification(id.hashCode);
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleteTask: $e');
      return false;
    }
  }
}
