import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../providers/timer_provider.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseProvider>().fetchCourses();
      context.read<TimerProvider>().fetchRecentSessions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();
    final courseProvider = context.watch<CourseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer Fokus Pomodoro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Pilihan Mata Kuliah Target
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Pilih Mata Kuliah untuk Fokus *'),
                  value: timerProvider.selectedCourseId,
                  items: courseProvider.courses.map((c) {
                    final color = Color(int.parse(c.colorHex.replaceFirst('#', '0xFF')));
                    return DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: timerProvider.isRunning
                      ? null
                      : (val) => timerProvider.selectCourse(val),
                ),
              ),
            ),
            const SizedBox(height: 36),

            // Lingkaran Timer Pomodoro
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: CircularProgressIndicator(
                    value: timerProvider.progressPercentage,
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFFF0F0F5),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      timerProvider.mode == TimerMode.focus
                          ? AppColors.primary
                          : AppColors.success,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timerProvider.mode == TimerMode.focus ? 'WAKTU FOKUS' : 'ISTIRAHAT',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: timerProvider.mode == TimerMode.focus
                            ? AppColors.primary
                            : AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timerProvider.formattedTime,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      timerProvider.mode == TimerMode.focus ? '25 Menit Belajar' : '5 Menit Istirahat',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Tombol Kontrol
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!timerProvider.isRunning)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                    ),
                    onPressed: timerProvider.selectedCourseId == null
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pilih mata kuliah terlebih dahulu sebelum mulai.')),
                            );
                          }
                        : () => timerProvider.startTimer(),
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: const Text('Mulai Fokus'),
                  )
                else
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.priorityMedium,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    onPressed: () => timerProvider.pauseTimer(),
                    icon: const Icon(Icons.pause_rounded, size: 24),
                    label: const Text('Jeda'),
                  ),
                const SizedBox(width: 14),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => timerProvider.resetTimer(),
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
