import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';
import '../models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _client = SupabaseService.instance.client;

  UserProfile? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _client.auth.currentUser != null;
  User? get currentUser => _client.auth.currentUser;

  AuthProvider() {
    _initAuthState();
  }

  void _initAuthState() {
    _client.auth.onAuthStateChange.listen((data) {
      if (data.session != null) {
        fetchProfile();
      } else {
        _profile = null;
        notifyListeners();
      }
    });
    if (isAuthenticated) {
      fetchProfile();
    }
  }

  Future<void> fetchProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      final res = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
      if (res != null) {
        _profile = UserProfile.fromJson(res);
      } else {
        // Buat profil jika belum ada
        final newProfile = UserProfile(
          id: user.id,
          fullName: user.userMetadata?['full_name'] ?? 'Mahasiswa',
        );
        await _client.from('profiles').insert(newProfile.toJson());
        _profile = newProfile;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      await fetchProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat masuk: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> resetPasswordForEmail(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _client.auth.resetPasswordForEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal mengirim email reset kata sandi: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> signUpWithEmail(String email, String password, String fullName) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (res.user != null) {
        await fetchProfile();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> updateProfile({
    required String fullName,
    String? university,
    String? major,
    required int semester,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      await _client.from('profiles').update({
        'full_name': fullName,
        'university': university,
        'major': major,
        'semester': semester,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id);

      await fetchProfile();
    } catch (e) {
      debugPrint('Gagal update profile: $e');
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    _profile = null;
    notifyListeners();
  }
}
