import 'package:flutter/material.dart';
import '../../../core/services/supabase_service.dart';
import '../models/note_model.dart';

class NoteProvider extends ChangeNotifier {
  final _client = SupabaseService.instance.client;

  List<NoteModel> _notes = [];
  bool _isLoading = false;
  String? _selectedCourseFilter;

  List<NoteModel> get notes {
    if (_selectedCourseFilter != null) {
      return _notes.where((n) => n.courseId == _selectedCourseFilter).toList();
    }
    return _notes;
  }

  bool get isLoading => _isLoading;
  String? get selectedCourseFilter => _selectedCourseFilter;

  void setCourseFilter(String? courseId) {
    _selectedCourseFilter = courseId;
    notifyListeners();
  }

  Future<void> fetchNotes() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final res = await _client
          .from('study_notes')
          .select('*, courses(*)')
          .eq('user_id', user.id)
          .order('updated_at', ascending: false);

      _notes = (res as List).map((e) => NoteModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error fetchNotes: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addNote({
    required String courseId,
    required String title,
    required String content,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return false;

    try {
      await _client.from('study_notes').insert({
        'user_id': user.id,
        'course_id': courseId,
        'title': title,
        'content': content,
      });

      await fetchNotes();
      return true;
    } catch (e) {
      debugPrint('Error addNote: $e');
      return false;
    }
  }

  Future<bool> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      await _client.from('study_notes').update({
        'title': title,
        'content': content,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', id);

      await fetchNotes();
      return true;
    } catch (e) {
      debugPrint('Error updateNote: $e');
      return false;
    }
  }

  Future<bool> deleteNote(String id) async {
    try {
      await _client.from('study_notes').delete().eq('id', id);
      _notes.removeWhere((n) => n.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleteNote: $e');
      return false;
    }
  }
}
