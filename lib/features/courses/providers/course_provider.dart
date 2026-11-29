import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../models/course_model.dart';

class CourseProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  List<CourseModel> _courses = [];
  bool _isLoading = false;

  List<CourseModel> get courses => _courses;
  bool get isLoading => _isLoading;

  Future<void> fetchCourses() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _client
          .from('courses')
          .select()
          .eq('user_id', user.id)
          .order('name', ascending: true);

      _courses = (res as List).map((e) => CourseModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetchCourses: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addCourse({
    required String name,
    String? lecturer,
    String? room,
    required String colorHex,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      await _client.from('courses').insert({
        'user_id': user.id,
        'name': name,
        'lecturer': lecturer,
        'room': room,
        'color_hex': colorHex,
      });
      await fetchCourses();
      return true;
    } catch (e) {
      debugPrint('Error addCourse: $e');
      return false;
    }
  }

  Future<bool> updateCourse({
    required String id,
    required String name,
    String? lecturer,
    String? room,
    required String colorHex,
  }) async {
    try {
      await _client.from('courses').update({
        'name': name,
        'lecturer': lecturer,
        'room': room,
        'color_hex': colorHex,
      }).eq('id', id);
      await fetchCourses();
      return true;
    } catch (e) {
      debugPrint('Error updateCourse: $e');
      return false;
    }
  }

  Future<bool> deleteCourse(String id) async {
    try {
      await _client.from('courses').delete().eq('id', id);
      _courses.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleteCourse: $e');
      return false;
    }
  }
}
