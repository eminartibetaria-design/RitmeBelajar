import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared_widgets/custom_card.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileDialog(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final profile = authProvider.profile;

    final nameController = TextEditingController(text: profile?.fullName ?? '');
    final univController = TextEditingController(text: profile?.university ?? '');
    final majorController = TextEditingController(text: profile?.major ?? '');
    int semester = profile?.semester ?? 1;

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Edit Profil Mahasiswa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: univController,
                      decoration: const InputDecoration(labelText: 'Nama Perguruan Tinggi / Kampus'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: majorController,
                      decoration: const InputDecoration(labelText: 'Program Studi / Jurusan'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: semester,
                      decoration: const InputDecoration(labelText: 'Semester Aktif'),
                      items: List.generate(14, (i) => i + 1).map((s) {
                        return DropdownMenuItem(value: s, child: Text('Semester $s'));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => semester = val);
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) return;
                        await authProvider.updateProfile(
                          fullName: nameController.text.trim(),
                          university: univController.text.trim().isEmpty ? null : univController.text.trim(),
                          major: majorController.text.trim().isEmpty ? null : majorController.text.trim(),
                          semester: semester,
                        );
                        if (context.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Simpan Perubahan'),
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
    final authProvider = context.watch<AuthProvider>();
    final profile = authProvider.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            // Avatar & Nama
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: AppColors.primaryContainer,
                    child: Text(
                      (profile?.fullName.isNotEmpty ?? false)
                          ? profile!.fullName[0].toUpperCase()
                          : 'M',
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    profile?.fullName ?? 'Mahasiswa',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    authProvider.currentUser?.email ?? '',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Kartu Data Akademik
            CustomCard(
              child: Column(
                children: [
                  _infoRow('Universitas', profile?.university ?? 'Belum diisi'),
                  const Divider(height: 24),
                  _infoRow('Program Studi', profile?.major ?? 'Belum diisi'),
                  const Divider(height: 24),
                  _infoRow('Semester Aktif', 'Semester ${profile?.semester ?? 1}'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Edit Profil
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _showEditProfileDialog(context),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profil'),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol Keluar (Sign Out)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF0F0),
                  foregroundColor: AppColors.priorityHigh,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await authProvider.signOut();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}
