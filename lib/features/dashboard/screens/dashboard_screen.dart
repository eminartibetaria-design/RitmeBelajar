import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/providers/course_provider.dart';
import '../../courses/screens/courses_screen.dart';
import '../../notes/screens/notes_screen.dart';
import '../../tasks/providers/task_provider.dart';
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
      context.read<CourseProvider>().fetchCourses();
      context.read<TaskProvider>().fetchTasks().then((_) {
        context.read<DashboardProvider>().generateRecommendation(context.read<TaskProvider>());
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final dashProvider = context.watch<DashboardProvider>();

    final pendingTasksCount = taskProvider.allTasks.where((t) => t.status != 'selesai').length;
    final completedTasksCount = taskProvider.allTasks.where((t) => t.status == 'selesai').length;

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
            icon: const Icon(Icons.bar_chart_rounded, color: AppColors.primary),
            tooltip: 'Evaluasi Belajar',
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
        onRefresh: () async {
          await context.read<CourseProvider>().fetchCourses();
          await context.read<TaskProvider>().fetchTasks();
          context.read<DashboardProvider>().generateRecommendation(context.read<TaskProvider>());
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KARTU REKOMENDASI BELAJAR (HIGHLIGHT CARD)
              if (dashProvider.recommendation != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFFA288E3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.25),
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
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  dashProvider.recommendation!.urgencyLevel == 'mendesak'
                                      ? 'MENDESAK'
                                      : 'FOKUS HARI INI',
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
                            dashProvider.recommendation!.courseName,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        dashProvider.recommendation!.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dashProvider.recommendation!.message,
                        style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // 2. RINGKASAN AKTIVITAS TUGAS
              const Text(
                'Status Tugas Kuliah',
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
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.priorityHigh,
                            ),
                          ),
                          const Text(
                            'Belum Selesai',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                          const Text(
                            'Sudah Selesai',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. MENU PINTAS (SHORTCUTS)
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
            ],
          ),
        ),
      ),
    );
  }
}
