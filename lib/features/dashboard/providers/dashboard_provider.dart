import 'package:flutter/material.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/providers/task_provider.dart';

class StudyRecommendation {
  final String title;
  final String message;
  final String courseName;
  final String urgencyLevel; // 'mendesak', 'peringatan', 'santai'
  final TaskModel? targetTask;

  StudyRecommendation({
    required this.title,
    required this.message,
    required this.courseName,
    required this.urgencyLevel,
    this.targetTask,
  });
}

class DashboardProvider extends ChangeNotifier {
  StudyRecommendation? _recommendation;
  StudyRecommendation? get recommendation => _recommendation;

  // Logika Cerdas Rekomendasi Belajar (Rule-Based)
  void generateRecommendation(TaskProvider taskProvider) {
    final pendingTasks = taskProvider.allTasks.where((t) => t.status != 'selesai').toList();

    if (pendingTasks.isEmpty) {
      _recommendation = StudyRecommendation(
        title: 'Semua Tugas Selesai! 🎉',
        message: 'Hebat! Tidak ada deadline mendesak saat ini. Kamu bisa me-review materi santai.',
        courseName: 'Santai',
        urgencyLevel: 'santai',
      );
      notifyListeners();
      return;
    }

    final now = DateTime.now();

    // 1. Cari tugas dengan deadline < 3 hari dan prioritas 'tinggi'
    final criticalTasks = pendingTasks.where((t) {
      final daysDiff = t.deadline.difference(now).inDays;
      return daysDiff <= 3 && t.priority == 'tinggi';
    }).toList();

    if (criticalTasks.isNotEmpty) {
      final target = criticalTasks.first;
      final remainingHours = target.deadline.difference(now).inHours;
      final timeText = remainingHours < 24 ? '$remainingHours jam lagi' : '${(remainingHours / 24).ceil()} hari lagi';

      _recommendation = StudyRecommendation(
        title: 'Prioritas Tertinggi Hari Ini ⚠️',
        message: 'Tugas "${target.title}" harus dikumpulkan $timeText. Luangkan sesi Pomodoro sekarang!',
        courseName: target.course?.name ?? 'Mata Kuliah',
        urgencyLevel: 'mendesak',
        targetTask: target,
      );
      notifyListeners();
      return;
    }

    // 2. Jika tidak ada prioritas tinggi, cari tugas dengan deadline paling dekat
    pendingTasks.sort((a, b) => a.deadline.compareTo(b.deadline));
    final closestTask = pendingTasks.first;
    final diffDays = closestTask.deadline.difference(now).inDays;

    _recommendation = StudyRecommendation(
      title: 'Tugas Terdekat Perlu Dicicil 📝',
      message: 'Tugas "${closestTask.title}" dikumpulkan ${diffDays <= 0 ? 'hari ini' : '$diffDays hari lagi'}. Mulai cicil sedikit demi sedikit!',
      courseName: closestTask.course?.name ?? 'Mata Kuliah',
      urgencyLevel: 'peringatan',
      targetTask: closestTask,
    );
    notifyListeners();
  }
}
