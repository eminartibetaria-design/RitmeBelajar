class AppConstants {
  static const String appName = 'RITMEBELAJAR';
  static const String appTagline = 'Asisten Jadwal & Fokus Belajar Mahasiswa';

  // Durasi Standar Pomodoro (Menit)
  static const int pomodoroFocusMinutes = 25;
  static const int pomodoroBreakMinutes = 5;

  // Prioritas
  static const String priorityLow = 'rendah';
  static const String priorityMedium = 'sedang';
  static const String priorityHigh = 'tinggi';

  // Status Tugas
  static const String statusPending = 'belum';
  static const String statusInProgress = 'sedang';
  static const String statusCompleted = 'selesai';

  // Hari dalam seminggu
  static const Map<int, String> daysMap = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };
}
