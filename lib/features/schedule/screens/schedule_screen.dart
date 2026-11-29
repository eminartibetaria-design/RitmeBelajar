import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../providers/schedule_provider.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _selectedDay = DateTime.now().weekday; // 1 = Senin .. 7 = Minggu

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScheduleProvider>().fetchSchedules();
      context.read<CourseProvider>().fetchCourses();
    });
  }

  void _showAddScheduleDialog(BuildContext context) {
    final courseProvider = context.read<CourseProvider>();
    if (courseProvider.courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan buat Mata Kuliah terlebih dahulu.')),
      );
      return;
    }

    String selectedCourseId = courseProvider.courses.first.id;
    int targetDay = _selectedDay;
    TimeOfDay selectedTime = const TimeOfDay(hour: 19, minute: 30);
    int durationMinutes = 60;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Jadwalkan Belajar Mandiri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedCourseId,
                    decoration: const InputDecoration(labelText: 'Mata Kuliah'),
                    items: courseProvider.courses.map((c) {
                      return DropdownMenuItem(value: c.id, child: Text(c.name));
                    }).toList>,
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCourseId = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: targetDay,
                    decoration: const InputDecoration(labelText: 'Hari Belajar'),
                    items: AppConstants.daysMap.entries.map((e) {
                      return DropdownMenuItem(value: e.key, child: Text(e.value));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => targetDay = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Jam Mulai', style: TextStyle(fontSize: 14)),
                    subtitle: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                    trailing: const Icon(Icons.access_time_rounded, color: AppColors.primary),
                    onTap: () async {
                      final picked = await showTimePicker(context: context, initialTime: selectedTime);
                      if (picked != null) setModalState(() => selectedTime = picked);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: durationMinutes,
                    decoration: const InputDecoration(labelText: 'Durasi Sesi'),
                    items: const [
                      DropdownMenuItem(value: 30, child: Text('30 Menit')),
                      DropdownMenuItem(value: 60, child: Text('60 Menit (1 Jam)')),
                      DropdownMenuItem(value: 90, child: Text('90 Menit')),
                      DropdownMenuItem(value: 120, child: Text('120 Menit (2 Jam)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => durationMinutes = val);
                    },
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      final timeStr = '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00';
                      await context.read<ScheduleProvider>().addSchedule(
                            courseId: selectedCourseId,
                            dayOfWeek: targetDay,
                            startTime: timeStr,
                            durationMinutes: durationMinutes,
                          );
                      if (context.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Simpan Jadwal'),
                  ),
                ],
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
    final daySchedules = scheduleProvider.getSchedulesForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Belajar Mingguan'),
      ),
      body: Column(
        children: [
          // Horizontal Day Selector
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 7,
              itemBuilder: (context, index) {
                final dayNumber = index + 1;
                final isSelected = dayNumber == _selectedDay;
                final dayName = AppConstants.daysMap[dayNumber]!;

                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = dayNumber),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : const Color(0xFFE5E5EB),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      dayName,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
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
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        itemCount: daySchedules.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final schedule = daySchedules[index];
                          final course = schedule.course;
                          final color = course != null
                              ? Color(int.parse(course.colorHex.replaceFirst('#', '0xFF')))
                              : AppColors.primary;

                          return CustomCard(
                            border: BorderSide(color: color.withOpacity(0.35), width: 1.5),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.15),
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
                                      Text(
                                        'Pukul ${schedule.startTime} WIB (${schedule.durationMinutes} Menit)',
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.priorityHigh),
                                  onPressed: () async {
                                    await scheduleProvider.deleteSchedule(schedule.id);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showAddScheduleDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
