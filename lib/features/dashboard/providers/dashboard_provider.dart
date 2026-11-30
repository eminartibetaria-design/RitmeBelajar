import 'package:flutter/material.dart';
import '../../schedule/providers/schedule_provider.dart';
import '../../tasks/models/task_model.dart';
import '../../tasks/providers/task_provider.dart';
import '../../timer/providers/timer_provider.dart';

class StudyRecommendation {
  final String title;
  final String message;
  final String courseName;
  final String urgencyLevel; // 'mendesak', 'peringatan', 'saran', 'santai'
  final IconData icon;
  final TaskModel? targetTask;

  StudyRecommendation({
    required this.title,
    required this.message,
    required this.courseName,
    required this.urgencyLevel,
    required this.icon,
    this.targetTask,
  });
}

class DashboardProvider extends ChangeNotifier {
  StudyRecommendation? _recommendation;
  StudyRecommendation? get recommendation => _recommendation;

  // Logika Cerdas Rekomendasi Belajar (Rule-Based Internal)
  void generateRecommendation({
    required TaskProvider taskProvider,
    ScheduleProvider? scheduleProvider,
    TimerProvider? timerProvider,
  }) {
    final pendingTasks = taskProvider.allTasks.where((t) => t.status != 'selesai').toList();
    final now = DateTime.now();

    // Aturan 1: Ada tugas prioritas tinggi dengan deadline < 3 hari
    final criticalTasks = pendingTasks.where((t) {
      final daysDiff = t.deadline.difference(now).inDays;
      return daysDiff <= 3 && t.priority == 'tinggi';
    }).toList();

    if (criticalTasks.isNotEmpty) {
      final target = criticalTasks.first;
      final remainingHours = target.deadline.difference(now).inHours;
      final timeText = remainingHours < 24
          ? (remainingHours <= 0 ? 'hari ini' : '$remainingHours jam lagi')
          : '${(remainingHours / 24).ceil()} hari lagi';

      _recommendation = StudyRecommendation(
        title: 'Prioritas Tertinggi Hari Ini ⚠️',
        message: 'Tugas "${target.title}" memiliki deadline $timeText dan berbobot tinggi. Luangkan sesi Pomodoro sekarang!',
        courseName: target.course?.name ?? 'Mata Kuliah',
        urgencyLevel: 'mendesak',
        icon: Icons.priority_high_rounded,
        targetTask: target,
      );
      notifyListeners();
      return;
    }

    // Aturan 2: Tugas terdekat yang perlu segera dicicil
    if (pendingTasks.isNotEmpty) {
      final sortedTasks = List<TaskModel>.from(pendingTasks)
        ..sort((a, b) => a.deadline.compareTo(b.deadline));
      final closest = sortedTasks.first;
      final diffDays = closest.deadline.difference(now).inDays;

      _recommendation = StudyRecommendation(
        title: 'Tugas Terdekat Perlu Dicicil 📝',
        message: 'Tugas "${closest.title}" dikumpulkan ${diffDays <= 0 ? 'hari ini' : '$diffDays hari lagi'}. Mulai cicil sedikit demi sedikit untuk menghindari sistem kebut semalam.',
        courseName: closest.course?.name ?? 'Mata Kuliah',
        urgencyLevel: 'peringatan',
        icon: Icons.assignment_late_rounded,
        targetTask: closest,
      );
      notifyListeners();
      return;
    }

    // Aturan 3: Pengguna belum memiliki jadwal belajar mandiri
    if (scheduleProvider != null && scheduleProvider.schedules.isEmpty) {
      _recommendation = StudyRecommendation(
        title: 'Yuk Atur Jadwal Belajarmu! 📅',
        message: 'Kamu belum memiliki jadwal belajar mingguan. Menetapkan waktu belajar teratur membantu membangun kebiasaan akademik yang konsisten.',
        courseName: 'Perencanaan',
        urgencyLevel: 'saran',
        icon: Icons.calendar_month_rounded,
      );
      notifyListeners();
      return;
    }

    // Aturan 4: Aktivitas belajar masih minim (kurang dari 2 sesi)
    if (timerProvider != null && timerProvider.recentSessions.length < 2) {
      _recommendation = StudyRecommendation(
        title: 'Mulai Ritme Belajarmu Hari Ini ⏱️',
        message: 'Kamu belum banyak mencatat sesi fokus. Coba luangkan 25 menit menggunakan Timer Pomodoro untuk me-review materi kuliah!',
        courseName: 'Fokus Belajar',
        urgencyLevel: 'saran',
        icon: Icons.timer_outlined,
      );
      notifyListeners();
      return;
    }

    // Aturan 5: Kondisi santai & semua tugas selesai
    _recommendation = StudyRecommendation(
      title: 'Semua Terkendali! 🎉',
      message: 'Hebat! Semua tugas telah selesai dan ritme belajarmu sangat baik. Istirahat sejenak atau baca catatan materi santai.',
      courseName: 'Luar Biasa',
      urgencyLevel: 'santai',
      icon: Icons.check_circle_outline_rounded,
    );
    notifyListeners();
  }
}
