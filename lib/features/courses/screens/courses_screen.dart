import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../models/course_model.dart';
import '../providers/course_provider.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  void _showCourseDialog(BuildContext context, [CourseModel? existing]) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final lecturerController = TextEditingController(text: existing?.lecturer ?? '');
    final roomController = TextEditingController(text: existing?.room ?? '');
    String selectedColor = existing?.colorHex ?? AppColors.coursePastelColors.first;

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
                  Text(
                    existing == null ? 'Tambah Mata Kuliah' : 'Edit Mata Kuliah',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nama Mata Kuliah *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lecturerController,
                    decoration: const InputDecoration(labelText: 'Dosen Pengampu (Opsional)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: roomController,
                    decoration: const InputDecoration(labelText: 'Ruangan / Lokasi (Opsional)'),
                  ),
                  const SizedBox(height: 16),
                  const Text('Pilih Warna Label:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: AppColors.coursePastelColors.map((colorHex) {
                      final isSelected = selectedColor == colorHex;
                      return GestureDetector(
                        onTap: () => setModalState(() => selectedColor = colorHex),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Color(int.parse(colorHex.replaceFirst('#', '0xFF'))),
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: Colors.black54, width: 2.5) : null,
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 18)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.trim().isEmpty) return;
                      final provider = context.read<CourseProvider>();
                      if (existing == null) {
                        await provider.addCourse(
                          name: nameController.text.trim(),
                          lecturer: lecturerController.text.trim().isEmpty ? null : lecturerController.text.trim(),
                          room: roomController.text.trim().isEmpty ? null : roomController.text.trim(),
                          colorHex: selectedColor,
                        );
                      } else {
                        await provider.updateCourse(
                          id: existing.id,
                          name: nameController.text.trim(),
                          lecturer: lecturerController.text.trim().isEmpty ? null : lecturerController.text.trim(),
                          room: roomController.text.trim().isEmpty ? null : roomController.text.trim(),
                          colorHex: selectedColor,
                        );
                      }
                      if (context.mounted) Navigator.pop(ctx);
                    },
                    child: Text(existing == null ? 'Simpan' : 'Perbarui'),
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
    final courseProvider = context.watch<CourseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Mata Kuliah'),
      ),
      body: courseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : courseProvider.courses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.school_outlined, size: 64, color: AppColors.textLight),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada mata kuliah',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tambahkan mata kuliah semester ini untuk mulai.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  itemCount: courseProvider.courses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final course = courseProvider.courses[index];
                    final color = Color(int.parse(course.colorHex.replaceFirst('#', '0xFF')));

                    return CustomCard(
                      border: BorderSide(color: color.withOpacity(0.4), width: 1.5),
                      child: Row(
                        children: [
                          Container(
                            width: 14,
                            height: 48,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  course.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                if (course.lecturer != null && course.lecturer!.isNotEmpty)
                                  Text(
                                    'Dosen: ${course.lecturer}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                if (course.room != null && course.room!.isNotEmpty)
                                  Text(
                                    'Ruang: ${course.room}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _showCourseDialog(context, course),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.priorityHigh),
                            onPressed: () async {
                              await courseProvider.deleteCourse(course.id);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => _showCourseDialog(context),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
