import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/course_provider.dart';
import '../../courses/screens/courses_screen.dart';
import '../../notes/screens/notes_screen.dart';
import '../../schedule/providers/schedule_provider.dart';
import '../../tasks/providers/task_provider.dart';
import '../../timer/providers/timer_provider.dart';
import '../providers/dashboard_provider.dart';
import 'evaluation_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAllData();
    });
  }

  Future<void> _refreshAllData() async {
    final courseProv = context.read<CourseProvider>();
    final taskProv = context.read<TaskProvider>();
    final schedProv = context.read<ScheduleProvider>();
    final timerProv = context.read<TimerProvider>();
    final dashProv = context.read<DashboardProvider>();

    await Future.wait([
      courseProv.fetchCourses(),
      taskProv.fetchTasks(),
      schedProv.fetchSchedules(),
      timerProv.fetchRecentSessions(),
    ]);

    dashProv.generateRecommendation(
      taskProvider: taskProv,
      scheduleProvider: schedProv,
      timerProvider: timerProv,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final scheduleProvider = context.watch<ScheduleProvider>();
    final timerProvider = context.watch<TimerProvider>();
    final dashProvider = context.watch<DashboardProvider>();

    final pendingTasksCount = taskProvider.allTasks.where((t) => t.status != 'selesai').length;
    final completedTasksCount = taskProvider.allTasks.where((t) => t.status == 'selesai').length;

    // Jadwal hari ini
    final todayWeekday = DateTime.now().weekday;
    final todaySchedules = scheduleProvider.getSchedulesForDay(todayWeekday);

    // Deadline terdekat (maksimal 3 tugas belum selesai diurutkan deadline terdekat)
    final upcomingDeadlines = taskProvider.allTasks
        .where((t) => t.status != 'selesai')
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    final nearestTasks = upcomingDeadlines.take(3).toList();

    // Total waktu belajar dari riwayat
    final totalStudyMinutes = timerProvider.recentSessions.fold<int>(0, (sum, s) => sum + s.durationMinutes);
    final totalStudyHours = (totalStudyMinutes / 60).toStringAsFixed(1);

    final todayFormatted = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${auth.profile?.fullName ?? "Mahasiswa"} 👋',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              todayFormatted,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.insights_rounded, color: AppColors.primary),
            tooltip: 'Evaluasi & Statistik Belajar',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EvaluationScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAllData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KARTU REKOMENDASI BELAJAR (RULE-BASED INTELLIGENCE)
              if (dashProvider.recommendation != null) ...[
                _buildRecommendationCard(dashProvider.recommendation!),
                const SizedBox(height: 20),
              ],

              // 2. RINGKASAN STATUS TUGAS
              const Text(
                'Status Tugas & Proyek',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomCard(
                      color: const Color(0xFFFFF4F2),
                      border: const BorderSide(color: Color(0xFFFFD5CE)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.pending_actions_rounded, color: AppColors.priorityHigh, size: 20),
                              Spacer(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$pendingTasksCount',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.priorityHigh,
                            ),
                          ),
                          const Text(
                            'Belum Selesai',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: CustomCard(
                      color: const Color(0xFFF2F9F6),
                      border: const BorderSide(color: Color(0xFFC7EBD9)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.task_alt_rounded, color: AppColors.success, size: 20),
                              Spacer(),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$completedTasksCount',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                          const Text(
                            'Sudah Selesai',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. RINGKASAN JADWAL BELAJAR HARI INI
              Row(
                children: [
                  const Text(
                    'Jadwal Belajar Hari Ini',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${todaySchedules.length} Sesi',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (todaySchedules.isEmpty)
                CustomCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F0F5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.event_available_rounded, color: AppColors.textSecondary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tidak ada jadwal belajar hari ini', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              Text('Waktu luang untuk istirahat atau mencicil tugas.', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...todaySchedules.map((s) {
                  final course = s.course;
                  Color color = AppColors.primary;
                  if (course != null && course.colorHex.isNotEmpty) {
                    try {
                      color = Color(int.parse(course.colorHex.replaceFirst('#', '0xFF')));
                    } catch (_) {}
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: CustomCard(
                      border: BorderSide(color: color.withValues(alpha: 0.3), width: 1.2),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.menu_book_rounded, color: color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course?.name ?? 'Mata Kuliah',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  'Pukul ${s.startTime} - ${s.endTime} WIB (${s.durationMinutes} menit)',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5FA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Hari Ini', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),

              // 4. DAFTAR DEADLINE TERDEKAT
              Row(
                children: [
                  const Text(
                    'Deadline Terdekat',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  if (nearestTasks.isNotEmpty)
                    Text(
                      '${upcomingDeadlines.length} Tugas Menunggu',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (nearestTasks.isEmpty)
                CustomCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Semua deadline beres! Tidak ada tugas mendesak.',
                            style: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.9), fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                ...nearestTasks.map((t) {
                  final daysLeft = t.deadline.difference(DateTime.now()).inDays;
                  final hoursLeft = t.deadline.difference(DateTime.now()).inHours;
                  final timeLabel = hoursLeft <= 0
                      ? 'Hari Ini!'
                      : (hoursLeft < 24 ? '$hoursLeft jam lagi' : '$daysLeft hari lagi');

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: CustomCard(
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 38,
                            decoration: BoxDecoration(
                              color: t.priority == 'tinggi'
                                  ? AppColors.priorityHigh
                                  : t.priority == 'sedang'
                                      ? AppColors.priorityMedium
                                      : AppColors.priorityLow,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                ),
                                Text(
                                  t.course?.name ?? 'Mata Kuliah',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: hoursLeft < 24 ? const Color(0xFFFFF0ED) : AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              timeLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: hoursLeft < 24 ? AppColors.priorityHigh : AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 24),

              // 5. RINGKASAN AKTIVITAS BELAJAR (POMODORO OVERVIEW)
              const Text(
                'Ringkasan Aktivitas Belajar',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              CustomCard(
                color: AppColors.primaryContainer,
                border: const BorderSide(color: Color(0xFFDDD2F3)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _activityStatItem('Total Waktu', '$totalStudyHours Jam', Icons.timer_outlined),
                    Container(width: 1, height: 36, color: const Color(0xFFCBBCE6)),
                    _activityStatItem('Sesi Selesai', '${timerProvider.recentSessions.length} Sesi', Icons.repeat_rounded),
                    Container(width: 1, height: 36, color: const Color(0xFFCBBCE6)),
                    _activityStatItem('Hari Ini', '${timerProvider.completedSessionsToday} Sesi', Icons.today_rounded),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 6. AKSES CEPAT (SHORTCUTS)
              const Text(
                'Akses Cepat',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CoursesScreen()),
                        );
                      },
                      child: const Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primaryContainer,
                            child: Icon(Icons.class_outlined, color: AppColors.primaryDark),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mata Kuliah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('Kelola SKS & Dosen', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const NotesScreen()),
                        );
                      },
                      child: const Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.secondaryContainer,
                            child: Icon(Icons.edit_note_rounded, color: AppColors.secondary),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Catatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text('Ringkasan Materi', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(StudyRecommendation rec) {
    Color gradientStart = AppColors.primary;
    Color gradientEnd = const Color(0xFFA288E3);

    if (rec.urgencyLevel == 'mendesak') {
      gradientStart = const Color(0xFFE76F51);
      gradientEnd = const Color(0xFFF4A261);
    } else if (rec.urgencyLevel == 'peringatan') {
      gradientStart = const Color(0xFF7E57C2);
      gradientEnd = const Color(0xFF5C6BC0);
    } else if (rec.urgencyLevel == 'saran') {
      gradientStart = const Color(0xFF5B8FB9);
      gradientEnd = const Color(0xFF7AA2E3);
    } else {
      gradientStart = const Color(0xFF43AA8B);
      gradientEnd = const Color(0xFF90BE6D);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [gradientStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradientStart.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(rec.icon, color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      rec.urgencyLevel.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                rec.courseName,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            rec.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rec.message,
            style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _activityStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryDark),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
