import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../courses/providers/course_provider.dart';
import '../../courses/screens/courses_screen.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
      context.read<CourseProvider>().fetchCourses();
    });
  }

  void _showTaskDialog(BuildContext context, [TaskModel? existing]) {
    final courseProvider = context.read<CourseProvider>();
    if (courseProvider.courses.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Mata Kuliah Belum Ada'),
          content: const Text('Silakan buat Mata Kuliah terlebih dahulu untuk mengaitkan tugas perkuliahan.'),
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

    final titleController = TextEditingController(text: existing?.title ?? '');
    final descController = TextEditingController(text: existing?.description ?? '');

    String selectedCourseId = existing?.courseId ?? courseProvider.courses.first.id;
    String selectedPriority = existing?.priority ?? AppConstants.priorityMedium;
    String selectedStatus = existing?.status ?? 'belum';
    DateTime selectedDeadline = existing?.deadline ?? DateTime.now().add(const Duration(days: 2)).copyWith(hour: 23, minute: 59);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final deadlineFormatted = DateFormat('EEEE, d MMMM yyyy - HH:mm', 'id_ID').format(selectedDeadline);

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
                      existing == null ? 'Tambah Tugas Baru' : 'Edit Tugas Kuliah',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Nama Tugas / Proyek *'),
                    ),
                    const SizedBox(height: 12),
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
                    TextField(
                      controller: descController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi / Petunjuk Pengerjaan',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Pilihan Deadline
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDeadline,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null && context.mounted) {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(selectedDeadline),
                          );
                          if (time != null) {
                            setModalState(() {
                              selectedDeadline = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                time.hour,
                                time.minute,
                              );
                            });
                          }
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Batas Waktu Pengumpulan (Deadline) *',
                          suffixIcon: Icon(Icons.event_available_rounded),
                        ),
                        child: Text(deadlineFormatted, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Tingkat Prioritas
                    DropdownButtonFormField<String>(
                      initialValue: selectedPriority,
                      decoration: const InputDecoration(labelText: 'Prioritas Tugas *'),
                      items: const [
                        DropdownMenuItem(
                          value: 'tinggi',
                          child: Row(
                            children: [
                              Icon(Icons.priority_high_rounded, color: AppColors.priorityHigh, size: 18),
                              SizedBox(width: 8),
                              Text('Tinggi (Mendesak / Bobot Besar)'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'sedang',
                          child: Row(
                            children: [
                              Icon(Icons.remove_rounded, color: AppColors.priorityMedium, size: 18),
                              SizedBox(width: 8),
                              Text('Sedang (Reguler)'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'rendah',
                          child: Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded, color: AppColors.priorityLow, size: 18),
                              SizedBox(width: 8),
                              Text('Rendah (Fleksibel)'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedPriority = val);
                      },
                    ),
                    if (existing != null) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(labelText: 'Status Pengerjaan *'),
                        items: const [
                          DropdownMenuItem(value: 'belum', child: Text('Belum dikerjakan')),
                          DropdownMenuItem(value: 'sedang', child: Text('Sedang dikerjakan')),
                          DropdownMenuItem(value: 'selesai', child: Text('Selesai')),
                        ],
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedStatus = val);
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (titleController.text.trim().isEmpty) return;
                        final taskProvider = context.read<TaskProvider>();

                        if (existing == null) {
                          await taskProvider.addTask(
                            courseId: selectedCourseId,
                            title: titleController.text.trim(),
                            description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                            deadline: selectedDeadline,
                            priority: selectedPriority,
                          );
                        } else {
                          await taskProvider.editTask(
                            id: existing.id,
                            courseId: selectedCourseId,
                            title: titleController.text.trim(),
                            description: descController.text.trim().isEmpty ? null : descController.text.trim(),
                            deadline: selectedDeadline,
                            priority: selectedPriority,
                            status: selectedStatus,
                          );
                        }

                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(existing == null ? 'Tugas berhasil ditambahkan!' : 'Tugas berhasil diperbarui!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                      child: Text(existing == null ? 'Simpan Tugas' : 'Perbarui Tugas'),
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

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'tinggi':
        return AppColors.priorityHigh;
      case 'sedang':
        return AppColors.priorityMedium;
      default:
        return AppColors.priorityLow;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'sedang':
        return 'Sedang Dikerjakan';
      case 'selesai':
        return 'Selesai';
      default:
        return 'Belum Dikerjakan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tugas & Deadline'),
        actions: [
          IconButton(
            tooltip: taskProvider.sortByNearest ? 'Urutan: Terdekat' : 'Urutan: Terjauh',
            icon: Icon(
              taskProvider.sortByNearest ? Icons.sort_rounded : Icons.swap_vert_rounded,
              color: AppColors.primary,
            ),
            onPressed: () => taskProvider.toggleSortOrder(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Status Horizontal
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterChip('Semua Status', 'semua', taskProvider.selectedStatusFilter, (val) => taskProvider.setStatusFilter(val)),
                const SizedBox(width: 8),
                _filterChip('Belum Dikerjakan', 'belum', taskProvider.selectedStatusFilter, (val) => taskProvider.setStatusFilter(val)),
                const SizedBox(width: 8),
                _filterChip('Sedang Dikerjakan', 'sedang', taskProvider.selectedStatusFilter, (val) => taskProvider.setStatusFilter(val)),
                const SizedBox(width: 8),
                _filterChip('Selesai', 'selesai', taskProvider.selectedStatusFilter, (val) => taskProvider.setStatusFilter(val)),
              ],
            ),
          ),

          // Filter Prioritas
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                const Text('Prioritas: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                _priorityFilterBadge('Semua', 'semua', taskProvider),
                const SizedBox(width: 6),
                _priorityFilterBadge('Tinggi', 'tinggi', taskProvider, AppColors.priorityHigh),
                const SizedBox(width: 6),
                _priorityFilterBadge('Sedang', 'sedang', taskProvider, AppColors.priorityMedium),
                const SizedBox(width: 6),
                _priorityFilterBadge('Rendah', 'rendah', taskProvider, AppColors.priorityLow),
              ],
            ),
          ),
          const Divider(height: 16, thickness: 0.8),

          Expanded(
            child: taskProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : taskProvider.tasks.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, size: 64, color: AppColors.textLight),
                            SizedBox(height: 12),
                            Text('Tidak ada tugas ditemukan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 4),
                            Text('Tekan tombol + di bawah untuk mencatat tugas baru.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 90),
                        itemCount: taskProvider.tasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final task = taskProvider.tasks[index];
                          final priorityColor = _getPriorityColor(task.priority);
                          final deadlineText = DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(task.deadline);
                          final isOverdue = task.deadline.isBefore(DateTime.now()) && task.status != 'selesai';

                          return CustomCard(
                            border: BorderSide(
                              color: isOverdue ? AppColors.priorityHigh.withValues(alpha: 0.5) : const Color(0xFFEFEFF5),
                              width: isOverdue ? 1.5 : 1.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // Status Badge / Switcher
                                    InkWell(
                                      onTap: () => _cycleStatus(task, taskProvider),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: task.status == 'selesai'
                                              ? AppColors.success.withValues(alpha: 0.15)
                                              : task.status == 'sedang'
                                                  ? AppColors.secondary.withValues(alpha: 0.15)
                                                  : const Color(0xFFEEEEF5),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              task.status == 'selesai'
                                                  ? Icons.check_circle_rounded
                                                  : task.status == 'sedang'
                                                      ? Icons.timelapse_rounded
                                                      : Icons.radio_button_unchecked_rounded,
                                              size: 14,
                                              color: task.status == 'selesai'
                                                  ? AppColors.success
                                                  : task.status == 'sedang'
                                                      ? AppColors.secondary
                                                      : AppColors.textSecondary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              _getStatusLabel(task.status),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: task.status == 'selesai'
                                                    ? AppColors.success
                                                    : task.status == 'sedang'
                                                        ? AppColors.secondary
                                                        : AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    // Priority Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: priorityColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        task.priority.toUpperCase(),
                                        style: TextStyle(
                                          color: priorityColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      icon: const Icon(Icons.more_vert_rounded, size: 20, color: AppColors.textLight),
                                      onSelected: (val) async {
                                        if (val == 'edit') {
                                          _showTaskDialog(context, task);
                                        } else if (val == 'delete') {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (ctx) => AlertDialog(
                                              title: const Text('Hapus Tugas?'),
                                              content: Text('Tugas "${task.title}" akan dihapus secara permanen.'),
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
                                            await taskProvider.deleteTask(task.id);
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
                                              Text('Edit Tugas'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(Icons.delete_outline, size: 18, color: AppColors.priorityHigh),
                                              SizedBox(width: 8),
                                              Text('Hapus Tugas', style: TextStyle(color: AppColors.priorityHigh)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  task.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    color: task.isCompleted ? AppColors.textLight : AppColors.textPrimary,
                                  ),
                                ),
                                if (task.description != null && task.description!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    task.description!,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month_outlined,
                                      size: 14,
                                      color: isOverdue ? AppColors.priorityHigh : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      deadlineText,
                                      style: TextStyle(
                                        color: isOverdue ? AppColors.priorityHigh : AppColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (task.course != null)
                                      Text(
                                        task.course!.name,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () => _showTaskDialog(context),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Tambah Tugas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _cycleStatus(TaskModel task, TaskProvider taskProvider) {
    String nextStatus;
    if (task.status == 'belum') {
      nextStatus = 'sedang';
    } else if (task.status == 'sedang') {
      nextStatus = 'selesai';
    } else {
      nextStatus = 'belum';
    }
    taskProvider.updateTaskStatus(task, nextStatus);
  }

  Widget _filterChip(String label, String value, String current, Function(String) onSelect) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: () => onSelect(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? AppColors.primary : const Color(0xFFE5E5EB)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _priorityFilterBadge(String label, String value, TaskProvider taskProvider, [Color? color]) {
    final isSelected = taskProvider.selectedPriorityFilter == value;
    return GestureDetector(
      onTap: () => taskProvider.setPriorityFilter(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? (color ?? AppColors.primary)
              : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? (color ?? AppColors.primary) : const Color(0xFFE0E0E6),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
