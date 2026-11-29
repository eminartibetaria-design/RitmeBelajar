import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'core/services/notification_service.dart';
import 'core/services/supabase_service.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/courses/providers/course_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/notes/providers/note_provider.dart';
import 'features/schedule/providers/schedule_provider.dart';
import 'features/tasks/providers/task_provider.dart';
import 'features/timer/providers/timer_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale tanggal Indonesia
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi Notifikasi Lokal Android
  await NotificationService.instance.initialize();

  // Inisialisasi Supabase
  await SupabaseService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: const RitmeBelajarApp(),
    ),
  );
}
