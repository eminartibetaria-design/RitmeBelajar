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
  bool _isPaused = false;
  DateTime? _targetEndTime;
  String? _selectedCourseId;
  int _completedSessionsToday = 0;
  List<StudySessionModel> _recentSessions = [];

  TimerMode get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  bool get isPaused => _isPaused;
  String? get selectedCourseId => _selectedCourseId;
  int get completedSessionsToday => _completedSessionsToday;
  List<StudySessionModel> get recentSessions => _recentSessions;

  String get formattedTime {
    final clamped = _remainingSeconds < 0 ? 0 : _remainingSeconds;
    final minutes = (clamped ~/ 60).toString().padLeft(2, '0');
    final seconds = (clamped % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get progressPercentage {
    final totalSeconds = _mode == TimerMode.focus
        ? AppConstants.pomodoroFocusMinutes * 60
        : AppConstants.pomodoroBreakMinutes * 60;
    final clamped = _remainingSeconds < 0 ? 0 : _remainingSeconds;
    return (1.0 - (clamped / totalSeconds)).clamp(0.0, 1.0);
  }

  void selectCourse(String? courseId) {
    _selectedCourseId = courseId;
    notifyListeners();
  }

  // 1. Tombol Mulai
  void startTimer() {
    if (_isRunning) return;
    _isRunning = true;
    _isPaused = false;
    _targetEndTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
    notifyListeners();

    _startPeriodicTicker();
  }

  // 2. Tombol Jeda
  void pauseTimer() {
    if (!_isRunning) return;
    _timer?.cancel();
    if (_targetEndTime != null) {
      _remainingSeconds = _targetEndTime!.difference(DateTime.now()).inSeconds;
      if (_remainingSeconds < 0) _remainingSeconds = 0;
    }
    _isRunning = false;
    _isPaused = true;
    notifyListeners();
  }

  // 3. Tombol Lanjutkan
  void resumeTimer() {
    if (_isRunning || !_isPaused) return;
    _isRunning = true;
    _isPaused = false;
    _targetEndTime = DateTime.now().add(Duration(seconds: _remainingSeconds));
    notifyListeners();

    _startPeriodicTicker();
  }

  // 4. Tombol Berhenti / Reset
  void stopTimer() {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    _targetEndTime = null;
    _mode = TimerMode.focus;
    _remainingSeconds = AppConstants.pomodoroFocusMinutes * 60;
    notifyListeners();
  }

  void _startPeriodicTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_targetEndTime != null) {
        final diff = _targetEndTime!.difference(DateTime.now()).inSeconds;
        if (diff > 0) {
          _remainingSeconds = diff;
          notifyListeners();
        } else {
          _remainingSeconds = 0;
          _onSessionComplete();
        }
      } else {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          notifyListeners();
        } else {
          _onSessionComplete();
        }
      }
    });
  }

  Future<void> _onSessionComplete() async {
    _timer?.cancel();
    _isRunning = false;
    _isPaused = false;
    _targetEndTime = null;

    if (_mode == TimerMode.focus) {
      // Simpan durasi belajar ke Supabase
      if (_selectedCourseId != null) {
        await _recordCompletedSession(AppConstants.pomodoroFocusMinutes);
      }
      _completedSessionsToday++;

      await NotificationService.instance.showInstantNotification(
        id: 999,
        title: 'Sesi Belajar Selesai! 🎉',
        body: 'Kerja luar biasa! Waktunya istirahat 5 menit untuk menyegarkan pikiran.',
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

  Future<void> _recordCompletedSession(int minutes) async {
    final user = _client.auth.currentUser;
    if (user == null || _selectedCourseId == null) return;

    try {
      await _client.from('study_sessions').insert({
        'user_id': user.id,
        'course_id': _selectedCourseId,
        'duration_minutes': minutes,
        'completed_at': DateTime.now().toIso8601String(),
      });
      await fetchRecentSessions();
    } catch (e) {
      debugPrint('Error _recordCompletedSession: $e');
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
          .limit(20);

      _recentSessions = (res as List).map((e) => StudySessionModel.fromJson(e)).toList();

      // Hitung sesi hari ini
      final now = DateTime.now();
      _completedSessionsToday = _recentSessions.where((s) {
        return s.completedAt.year == now.year &&
            s.completedAt.month == now.month &&
            s.completedAt.day == now.day;
      }).length;

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetchRecentSessions: $e');
    }
  }
}
