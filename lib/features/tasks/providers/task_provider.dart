import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  List<TaskModel> _tasks = [];
  bool _isLoading = false;

  String _selectedStatusFilter = 'semua'; // 'semua', 'belum', 'sedang', 'selesai'
  String _selectedPriorityFilter = 'semua'; // 'semua', 'tinggi', 'sedang', 'rendah'
  bool _sortByNearest = true; // true = terdekat, false = terjauh

  String get selectedStatusFilter => _selectedStatusFilter;
  String get selectedPriorityFilter => _selectedPriorityFilter;
  bool get sortByNearest => _sortByNearest;
  bool get isLoading => _isLoading;
  List<TaskModel> get allTasks => _tasks;

  List<TaskModel> get tasks {
    var result = List<TaskModel>.from(_tasks);

    // 1. Filter Status
    if (_selectedStatusFilter == 'belum') {
      result = result.where((t) => t.status == 'belum').toList();
    } else if (_selectedStatusFilter == 'sedang') {
      result = result.where((t) => t.status == 'sedang').toList();
    } else if (_selectedStatusFilter == 'selesai') {
      result = result.where((t) => t.status == 'selesai').toList();
    }

    // 2. Filter Prioritas
    if (_selectedPriorityFilter != 'semua') {
      result = result.where((t) => t.priority == _selectedPriorityFilter).toList();
    }

    // 3. Urutkan Deadline
    result.sort((a, b) => _sortByNearest
        ? a.deadline.compareTo(b.deadline)
        : b.deadline.compareTo(a.deadline));

    return result;
  }

  void setStatusFilter(String filter) {
    _selectedStatusFilter = filter;
    notifyListeners();
  }

  void setPriorityFilter(String priority) {
    _selectedPriorityFilter = priority;
    notifyListeners();
  }

  void toggleSortOrder() {
    _sortByNearest = !_sortByNearest;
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
    String status = 'belum',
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
        'status': status,
      }).select().single();

      final taskId = res['id'] as String;
      _scheduleTaskReminder(taskId, title, deadline);

      await fetchTasks();
      return true;
    } catch (e) {
      debugPrint('Error addTask: $e');
      return false;
    }
  }

  Future<bool> editTask({
    required String id,
    required String courseId,
    required String title,
    String? description,
    required DateTime deadline,
    required String priority,
    required String status,
  }) async {
    try {
      await _client.from('tasks').update({
        'course_id': courseId,
        'title': title,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'priority': priority,
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      // Batalkan notifikasi lama dan jadwalkan ulang jika belum selesai
      await NotificationService.instance.cancelNotification(id.hashCode);
      if (status != 'selesai') {
        _scheduleTaskReminder(id, title, deadline);
      }

      await fetchTasks();
      return true;
    } catch (e) {
      debugPrint('Error editTask: $e');
      return false;
    }
  }

  Future<bool> updateTaskStatus(TaskModel task, String newStatus) async {
    try {
      await _client.from('tasks').update({
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', task.id);

      if (newStatus == 'selesai') {
        await NotificationService.instance.cancelNotification(task.id.hashCode);
      } else {
        _scheduleTaskReminder(task.id, task.title, task.deadline);
      }

      await fetchTasks();
      return true;
    } catch (e) {
      debugPrint('Error updateTaskStatus: $e');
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

  void _scheduleTaskReminder(String taskId, String title, DateTime deadline) {
    try {
      // Jadwalkan pengingat H-1 jam 19:00 atau 3 jam sebelum deadline jika kurang dari 1 hari
      final now = DateTime.now();
      DateTime reminderTime;

      if (deadline.difference(now).inHours > 24) {
        reminderTime = deadline.subtract(const Duration(days: 1)).copyWith(hour: 19, minute: 0);
      } else {
        reminderTime = deadline.subtract(const Duration(hours: 3));
      }

      if (reminderTime.isAfter(now)) {
        NotificationService.instance.scheduleNotification(
          id: taskId.hashCode,
          title: 'Pengingat Deadline Tugas! ⏰',
          body: 'Tugas "$title" mendekati batas pengumpulan. Selesaikan sebelum waktu habis!',
          scheduledDate: reminderTime,
        );
      }
    } catch (e) {
      debugPrint('Error _scheduleTaskReminder: $e');
    }
  }
}
