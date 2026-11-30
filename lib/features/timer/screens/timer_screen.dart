import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../../courses/screens/courses_screen.dart';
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

    final isFocusMode = timerProvider.mode == TimerMode.focus;
    final themeColor = isFocusMode ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer Belajar Pomodoro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Pilihan Mata Kuliah Target
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: courseProvider.courses.isEmpty
                  ? InkWell(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const CoursesScreen()));
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text('Tambah Mata Kuliah Dahulu', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                      ),
                    )
                  : DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Pilih Mata Kuliah untuk Fokus *'),
                        value: timerProvider.selectedCourseId,
                        items: courseProvider.courses.map((c) {
                          Color color = AppColors.primary;
                          try {
                            color = Color(int.parse(c.colorHex.replaceFirst('#', '0xFF')));
                          } catch (_) {}
                          return DropdownMenuItem(
                            value: c.id,
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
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
            const SizedBox(height: 24),

            // Indikator Mode Sesi
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: themeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFocusMode ? Icons.local_fire_department_rounded : Icons.coffee_rounded,
                    size: 16,
                    color: themeColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isFocusMode ? 'SESI FOKUS (25 MENIT)' : 'WAKTU ISTIRAHAT (5 MENIT)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: themeColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Lingkaran Timer Pomodoro
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: timerProvider.progressPercentage,
                    strokeWidth: 12,
                    backgroundColor: const Color(0xFFECECF4),
                    valueColor: AlwaysStoppedAnimation<Color>(themeColor),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timerProvider.formattedTime,
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timerProvider.isRunning
                          ? 'Sedang Berjalan...'
                          : timerProvider.isPaused
                              ? 'Dijeda'
                              : 'Siap Belajar',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 36),

            // Empat Tombol Kontrol: Mulai, Jeda, Lanjutkan, Berhenti
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. Tombol Mulai (jika belum berjalan dan tidak dijeda)
                if (!timerProvider.isRunning && !timerProvider.isPaused)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      if (timerProvider.selectedCourseId == null && courseProvider.courses.isNotEmpty) {
                        timerProvider.selectCourse(courseProvider.courses.first.id);
                      }
                      timerProvider.startTimer();
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: const Text('Mulai Belajar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),

                // 2. Tombol Jeda (saat sedang berjalan)
                if (timerProvider.isRunning) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.priorityMedium,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => timerProvider.pauseTimer(),
                    icon: const Icon(Icons.pause_rounded, size: 24),
                    label: const Text('Jeda', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 14),
                ],

                // 3. Tombol Lanjutkan (saat sedang dijeda)
                if (timerProvider.isPaused) ...[
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => timerProvider.resumeTimer(),
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: const Text('Lanjutkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 14),
                ],

                // 4. Tombol Berhenti (saat berjalan atau dijeda)
                if (timerProvider.isRunning || timerProvider.isPaused)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.priorityHigh,
                      side: const BorderSide(color: AppColors.priorityHigh),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Hentikan Sesi?'),
                          content: const Text('Waktu belajar sesi ini akan direset kembali ke 25 menit.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Lanjut')),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.priorityHigh),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Hentikan'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        timerProvider.stopTimer();
                      }
                    },
                    icon: const Icon(Icons.stop_rounded, size: 22),
                    label: const Text('Berhenti', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            const SizedBox(height: 36),

            // Ringkasan Sesi Hari Ini
            CustomCard(
              color: AppColors.primaryContainer,
              border: const BorderSide(color: Color(0xFFE4DAF5)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoItem('Sesi Selesai Hari Ini', '${timerProvider.completedSessionsToday} Sesi', Icons.check_circle_outline_rounded),
                  Container(width: 1, height: 36, color: const Color(0xFFDDD2F3)),
                  _infoItem('Durasi Tercatat', '${timerProvider.completedSessionsToday * 25} Menit', Icons.timer_outlined),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Riwayat Sesi Terbaru
            Row(
              children: [
                const Text(
                  'Riwayat Belajar Terakhir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${timerProvider.recentSessions.length} Catatan',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (timerProvider.recentSessions.isEmpty)
              const CustomCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Belum ada riwayat sesi belajar.\nSelesaikan sesi Pomodoro 25 menit untuk mulai mencatat!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: timerProvider.recentSessions.take(5).length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final session = timerProvider.recentSessions[index];
                  final formattedDate = DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(session.completedAt);

                  return CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.check_rounded, color: AppColors.success, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.course?.name ?? 'Sesi Belajar Mandiri',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              Text(
                                formattedDate,
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${session.durationMinutes} m',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.primaryDark),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _infoItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryDark),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
        Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
