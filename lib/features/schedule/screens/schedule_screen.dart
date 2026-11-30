import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../../courses/screens/courses_screen.dart';
import '../models/schedule_model.dart';
import '../providers/schedule_provider.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with SingleTickerProviderStateMixin {
  late TabController _viewModeTabController;
  int _selectedDay = DateTime.now().weekday; // 1 = Senin .. 7 = Minggu

  @override
  void initState() {
    super.initState();
    _viewModeTabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScheduleProvider>().fetchSchedules();
      context.read<CourseProvider>().fetchCourses();
    });
  }

  @override
  void dispose() {
    _viewModeTabController.dispose();
    super.dispose();
  }

  void _showScheduleDialog(BuildContext context, [ScheduleModel? existing]) {
    final courseProvider = context.read<CourseProvider>();
    if (courseProvider.courses.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Mata Kuliah Belum Tersedia'),
          content: const Text('Silakan tambahkan minimal satu Mata Kuliah terlebih dahulu agar dapat membuat jadwal belajar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const CoursesScreen()));
              },
              child: const Text('Tambah Mata Kuliah'),
            ),
          ],
        ),
      );
      return;
    }

    String selectedCourseId = existing?.courseId ?? courseProvider.courses.first.id;
    int targetDay = existing?.dayOfWeek ?? _selectedDay;

    TimeOfDay startTime = const TimeOfDay(hour: 19, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 20, minute: 30);

    if (existing != null) {
      final parts = existing.startTime.split(':');
      startTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      final endParts = existing.endTime.split(':');
      endTime = TimeOfDay(hour: int.parse(endParts[0]), minute: int.parse(endParts[1]));
    }

    final notesController = TextEditingController(text: existing?.activityNotes ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final startText = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
            final endText = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

            // Hitung durasi menit
            final startMin = startTime.hour * 60 + startTime.minute;
            final endMin = endTime.hour * 60 + endTime.minute;
            var duration = endMin - startMin;
            if (duration <= 0) duration += 24 * 60; // Jika lewat tengah malam

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null ? 'Jadwalkan Belajar Mandiri' : 'Edit Jadwal Belajar',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCourseId,
                      decoration: const InputDecoration(labelText: 'Mata Kuliah *'),
                      items: courseProvider.courses.map((c) {
                        return DropdownMenuItem(value: c.id, child: Text(c.name));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedCourseId = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: targetDay,
                      decoration: const InputDecoration(labelText: 'Hari Belajar *'),
                      items: AppConstants.daysMap.entries.map((e) {
                        return DropdownMenuItem(value: e.key, child: Text(e.value));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => targetDay = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Pilihan Waktu Mulai & Waktu Selesai
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (picked != null) {
                                setModalState(() => startTime = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Waktu Mulai',
                                suffixIcon: Icon(Icons.access_time_rounded),
                              ),
                              child: Text(startText, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: endTime,
                              );
                              if (picked != null) {
                                setModalState(() => endTime = picked);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Waktu Selesai',
                                suffixIcon: Icon(Icons.alarm_off_rounded),
                              ),
                              child: Text(endText, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Durasi belajar: $duration menit (Pengingat otomatis H-15 menit)',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Keterangan Kegiatan (Opsional)',
                        hintText: 'Misal: Review Bab 4 & latihan soal persiapan UTS',
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        final provider = context.read<ScheduleProvider>();
                        final course = courseProvider.courses.firstWhere((c) => c.id == selectedCourseId);

                        if (existing == null) {
                          await provider.addSchedule(
                            courseId: selectedCourseId,
                            dayOfWeek: targetDay,
                            startTime: startText,
                            durationMinutes: duration,
                            activityNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                            courseName: course.name,
                          );
                        } else {
                          await provider.editSchedule(
                            id: existing.id,
                            courseId: selectedCourseId,
                            dayOfWeek: targetDay,
                            startTime: startText,
                            durationMinutes: duration,
                            activityNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                            courseName: course.name,
                          );
                        }

                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(existing == null ? 'Jadwal berhasil ditambahkan!' : 'Jadwal berhasil diperbarui!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                      child: Text(existing == null ? 'Simpan Jadwal' : 'Perbarui Jadwal'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Belajar'),
        bottom: TabBar(
          controller: _viewModeTabController,
          labelColor: AppColors.primaryDark,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.view_day_rounded, size: 20), text: 'Jadwal Harian'),
            Tab(icon: Icon(Icons.view_week_rounded, size: 20), text: 'Jadwal Mingguan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _viewModeTabController,
        children: [
          _buildDailyView(scheduleProvider),
          _buildWeeklyView(scheduleProvider),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _showScheduleDialog(context),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Jadwal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // Tampilan 1: Jadwal Harian
  Widget _buildDailyView(ScheduleProvider scheduleProvider) {
    final daySchedules = scheduleProvider.getSchedulesForDay(_selectedDay);

    return Column(
      children: [
        // Horizontal Day Selector (Senin - Minggu)
        Container(
          height: 60,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 7,
            itemBuilder: (context, index) {
              final dayNumber = index + 1;
              final isSelected = dayNumber == _selectedDay;
              final dayName = AppConstants.daysMap[dayNumber]!;
              final countForDay = scheduleProvider.getSchedulesForDay(dayNumber).length;

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = dayNumber),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : const Color(0xFFE5E5EB),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        dayName,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      if (countForDay > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white.withValues(alpha: 0.3) : AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$countForDay',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: scheduleProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : daySchedules.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.event_busy_rounded, size: 60, color: AppColors.textLight),
                          const SizedBox(height: 12),
                          Text(
                            'Belum ada jadwal di hari ${AppConstants.daysMap[_selectedDay]}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          const Text('Tambahkan jadwal belajar mandiri kamu!', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 90),
                      itemCount: daySchedules.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return _buildScheduleCard(daySchedules[index], scheduleProvider);
                      },
                    ),
        ),
      ],
    );
  }

  // Tampilan 2: Jadwal Mingguan
  Widget _buildWeeklyView(ScheduleProvider scheduleProvider) {
    if (scheduleProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (scheduleProvider.schedules.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month_rounded, size: 60, color: AppColors.textLight),
            SizedBox(height: 12),
            Text(
              'Belum ada jadwal mingguan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 6),
            Text(
              'Tekan tombol Tambah Jadwal untuk mulai mengatur ritme belajar.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 90),
      itemCount: 7,
      itemBuilder: (context, index) {
        final dayNumber = index + 1;
        final dayName = AppConstants.daysMap[dayNumber]!;
        final schedulesForDay = scheduleProvider.getSchedulesForDay(dayNumber);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dayNumber == DateTime.now().weekday ? AppColors.primary : AppColors.textLight,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    dayName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: dayNumber == DateTime.now().weekday ? AppColors.primaryDark : AppColors.textPrimary,
                    ),
                  ),
                  if (dayNumber == DateTime.now().weekday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Hari Ini', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    '${schedulesForDay.length} Sesi',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (schedulesForDay.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF0F0F5)),
                  ),
                  child: const Text(
                    'Tidak ada aktivitas belajar',
                    style: TextStyle(fontSize: 12, color: AppColors.textLight, fontStyle: FontStyle.italic),
                  ),
                )
              else
                ...schedulesForDay.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildScheduleCard(s, scheduleProvider),
                    )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScheduleCard(ScheduleModel schedule, ScheduleProvider scheduleProvider) {
    final course = schedule.course;
    Color color = AppColors.primary;
    if (course != null && course.colorHex.isNotEmpty) {
      try {
        color = Color(int.parse(course.colorHex.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    return CustomCard(
      border: BorderSide(color: color.withValues(alpha: 0.35), width: 1.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.menu_book_rounded, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course?.name ?? 'Mata Kuliah',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time_filled_rounded, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${schedule.startTime} - ${schedule.endTime} WIB',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${schedule.durationMinutes} Menit)',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                if (schedule.activityNotes != null && schedule.activityNotes!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5FA),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      schedule.activityNotes!,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.textLight),
            onSelected: (val) async {
              if (val == 'edit') {
                _showScheduleDialog(context, schedule);
              } else if (val == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus Jadwal?'),
                    content: Text('Jadwal belajar ${course?.name ?? ""} akan dihapus.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.priorityHigh),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await scheduleProvider.deleteSchedule(schedule.id);
                }
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: AppColors.priorityHigh),
                    SizedBox(width: 8),
                    Text('Hapus', style: TextStyle(color: AppColors.priorityHigh)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
