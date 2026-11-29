import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../../tasks/providers/task_provider.dart';
import '../../timer/providers/timer_provider.dart';

class EvaluationScreen extends StatefulWidget {
  const EvaluationScreen({super.key});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TimerProvider>().fetchRecentSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final courseProvider = context.watch<CourseProvider>();

    final totalMinutes = timerProvider.recentSessions.fold<int>(
      0,
      (sum, s) => sum + s.durationMinutes,
    );
    final totalHours = (totalMinutes / 60).toStringAsFixed(1);
    final totalSessions = timerProvider.recentSessions.length;
    final completedTasks = taskProvider.allTasks.where((t) => t.status == 'selesai').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evaluasi & Statistik Belajar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // KARTU STATISTIK UTAMA
            CustomCard(
              color: AppColors.primaryContainer,
              border: const BorderSide(color: Color(0xFFDDD2F3)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('Total Waktu', '$totalHours Jam', Icons.access_time_filled_rounded),
                  _divider(),
                  _statItem('Sesi Selesai', '$totalSessions Sesi', Icons.repeat_rounded),
                  _divider(),
                  _statItem('Tugas Selesai', '$completedTasks Tugas', Icons.check_circle_rounded),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'Distribusi Waktu Belajar per Mata Kuliah',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            if (courseProvider.courses.isEmpty || totalMinutes == 0)
              const CustomCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada data sesi belajar yang tercatat.\nMulai sesi Pomodoro untuk melihat perkembangan!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              )
            else
              CustomCard(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 40,
                          sections: courseProvider.courses.map((course) {
                            final courseMinutes = timerProvider.recentSessions
                                .where((s) => s.courseId == course.id)
                                .fold<int>(0, (sum, s) => sum + s.durationMinutes);

                            final percentage = totalMinutes > 0
                                ? (courseMinutes / totalMinutes * 100)
                                : 0.0;

                            return PieChartSectionData(
                              color: Color(int.parse(course.colorHex.replaceFirst('#', '0xFF'))),
                              value: courseMinutes.toDouble() > 0 ? courseMinutes.toDouble() : 1,
                              title: '${percentage.toStringAsFixed(0)}%',
                              radius: 45,
                              titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Legend
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: courseProvider.courses.map((course) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Color(int.parse(course.colorHex.replaceFirst('#', '0xFF'))),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(course.name, style: const TextStyle(fontSize: 12)),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryDark, size: 22),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _divider() {
    return Container(
      height: 40,
      width: 1,
      color: Colors.black.withOpacity(0.08),
    );
  }
}
