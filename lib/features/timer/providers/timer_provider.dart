import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/supabase_service.dart';
import '../models/study_session_model.dart';

enum TimerMode { focus, rest }

class TimerProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  Timer? _timer;
  TimerMode _mode = TimerMode.focus;
  int _remainingSeconds = AppConstants.pomodoroFocusMinutes * 60;
  bool _isRunning = false;
  String? _selectedCourseId;
  int _completedSessionsToday = 0;
  List<StudySessionModel> _recentSessions = [];

  TimerMode get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  String? get selectedCourseId => _selectedCourseId;
  int get completedSessionsToday => _completedSessionsToday;
  List<StudySessionModel> get recentSessions => _recentSessions;

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get progressPercentage {
    final totalSeconds = _mode == TimerMode.focus
        ? AppConstants.pomodoroFocusMinutes * 60
        : AppConstants.pomodoroBreakMinutes * 60;
    return 1.0 - (_remainingSeconds / totalSeconds);
  }

  void selectCourse(String? courseId) {
    _selectedCourseId = courseId;
    notifyListeners();
  }

  void startTimer() {
    if (_isRunning) return;
    _isRunning = true;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _onSessionComplete();
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _isRunning = false;
    _mode = TimerMode.focus;
    _remainingSeconds = AppConstants.pomodoroFocusMinutes * 60;
    notifyListeners();
  }

  Future<void> _onSessionComplete() async {
    _timer?.cancel();
    _isRunning = false;

    if (_mode == TimerMode.focus) {
      // Simpan durasi ke Supabase
      if (_selectedCourseId != null) {
        await _recordCompletedSession(AppConstants.pomodoroFocusMinutes);
      }

      await NotificationService.instance.showInstantNotification(
        id: 999,
        title: 'Sesi Belajar Selesai! 🎉',
        body: 'Kerja bagus! Waktunya istirahat 5 menit untuk menyegarkan pikiran.',
      );

      _mode = TimerMode.rest;
      _remainingSeconds = AppConstants.pomodoroBreakMinutes * 60;
    } else {
      await NotificationService.instance.showInstantNotification(
        id: 998,
        title: 'Waktu Istirahat Habis! 🚀',
        body: 'Yuk mulai sesi fokus berikutnya untuk menjaga ritme belajarmu!',
      );

      _mode = TimerMode.focus;
      _remainingSeconds = AppConstants.pomodoroFocusMinutes * 60;
    }
    notifyListeners();
  }

  Future<void> _recordCompletedSession(int durationMinutes) async {
    final user = _client.auth.currentUser;
    if (user == null || _selectedCourseId == null) return;

    try {
      await _client.from('study_sessions').insert({
        'user_id': user.id,
        'course_id': _selectedCourseId,
        'duration_minutes': durationMinutes,
        'completed_at': DateTime.now().toIso8601String(),
      });
      _completedSessionsToday++;
      await fetchRecentSessions();
    } catch (e) {
      debugPrint('Error recordCompletedSession: $e');
    }
  }

  Future<void> fetchRecentSessions() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      final res = await _client
          .from('study_sessions')
          .select('*, courses(*)')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false)
          .limit(10);

      _recentSessions = (res as List).map((e) => StudySessionModel.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetchRecentSessions: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
