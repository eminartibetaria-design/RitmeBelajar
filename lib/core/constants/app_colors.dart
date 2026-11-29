import 'package:flutter/material.dart';

class AppColors {
  // Palet Warna Pastel Utama
  static const Color primary = Color(0xFF8E7AB5); // Ungu Pastel
  static const Color primaryLight = Color(0xFFB9A7D6);
  static const Color primaryDark = Color(0xFF674188);
  static const Color primaryContainer = Color(0xFFF1EAFF);

  // Aksen Biru Lembut
  static const Color secondary = Color(0xFF7AA2E3);
  static const Color secondaryContainer = Color(0xFFE8F1FD);

  // Background & Surface
  static const Color background = Color(0xFFF9F9FB);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Warna Teks
  static const Color textPrimary = Color(0xFF2D2B3A);
  static const Color textSecondary = Color(0xFF757482);
  static const Color textLight = Color(0xFFA5A4B2);

  // Indikator Prioritas / Status
  static const Color priorityHigh = Color(0xFFF07167); // Coral Red
  static const Color priorityMedium = Color(0xFFF9C74F); // Soft Amber
  static const Color priorityLow = Color(0xFF90BE6D); // Sage Green
  static const Color success = Color(0xFF43AA8B);
  static const Color warning = Color(0xFFF8961E);

  // Pilihan Warna Pastel untuk Mata Kuliah
  static const List<String> coursePastelColors = [
    '#8E7AB5', // Ungu
    '#7AA2E3', // Biru
    '#90BE6D', // Hijau Sage
    '#F07167', // Merah Pastel
    '#F9C74F', // Kuning Pastel
    '#F38181', // Coral Soft
    '#6A0572', // Plum
    '#00B4D8', // Sky Blue
  ];
}
