import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.role.toLowerCase().trim() == 'admin';

  final _supabase = Supabase.instance.client;

  /*
  ========================
  LOGIN
  ========================
  */
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔐 [AUTH] Supabase Login attempt: $email');

      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email dan password harus diisi');
      }

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login gagal, user tidak ditemukan');
      }

      // Load additional profile data (role, name)
      await loadUserProfile();

      print('✅ [AUTH] Login successful for: ${response.user!.email}');
      _error = null;
      return true;
    } catch (e) {
      print('❌ [AUTH] Login failed: $e');
      _error = e.toString().replaceAll('AuthException: ', '').replaceAll('Exception: ', '');
      _user = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
  ========================
  REGISTER
  ========================
  */
  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📝 [AUTH] Supabase Register attempt: $email');

      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        throw Exception('Semua field harus diisi');
      }

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      if (response.user == null) {
        throw Exception('Registrasi gagal');
      }

      print('✅ [AUTH] Registration successful. Verification email sent.');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Registration failed: $e');
      _error = e.toString().replaceAll('AuthException: ', '').replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
  ========================
  VERIFY EMAIL OTP (Supabase)
  ========================
  */
  Future<void> verifyEmail(String email, String otp) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('✉️ [AUTH] Verifying OTP for: $email');
      
      await _supabase.auth.verifyOTP(
        token: otp,
        type: OtpType.signup,
        email: email,
      );

      print('✅ [AUTH] Email verified successfully');
      
      // After verification, try to load profile
      await loadUserProfile();
      
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Email verification failed: $e');
      _error = e.toString().replaceAll('AuthException: ', '').replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
  ========================
  RESEND OTP
  ========================
  */
  Future<void> resendOTP(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔁 [AUTH] Resending OTP to: $email');
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      print('✅ [AUTH] OTP resent successfully');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Resend OTP failed: $e');
      _error = e.toString().replaceAll('AuthException: ', '').replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
  ========================
  LOGOUT
  ========================
  */
  Future<void> logout() async {
    print('🚪 [AUTH] Logout');

    try {
      await _supabase.auth.signOut();
    } catch (e) {
      print('⚠️ [AUTH] Supabase logout failed: $e');
    }

    _user = null;
    _error = null;
    notifyListeners();
  }

  /*
  ========================
  CHECK AUTH
  ========================
  */
  Future<void> checkAuth() async {
    final session = _supabase.auth.currentSession;

    print('🔍 [AUTH] Check auth:');
    print('   - Session exists: ${session != null}');

    if (session != null) {
      try {
        await loadUserProfile();
        print('✅ [AUTH] User loaded from Supabase session');
      } catch (e) {
        print('❌ [AUTH] Error during checkAuth: $e');
        await logoutSilently();
      }
    } else {
      _user = null;
      print('⚠️ [AUTH] No active session');
    }

    notifyListeners();
  }

  /*
  ========================
  LOAD USER PROFILE
  ========================
  */
  Future<void> loadUserProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final profileData = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      _user = UserModel(
        id: user.id,
        name: profileData['name'] ?? user.userMetadata?['name'] ?? 'User',
        email: user.email ?? profileData['email'] ?? '',
        role: profileData['role'] ?? 'user',
        token: _supabase.auth.currentSession?.accessToken,
      );

      print('👤 [AUTH] Profile loaded: ${_user?.name} (${_user?.role})');
      notifyListeners();
    } catch (e) {
      print('🚨 [AUTH] Failed to load profile: $e');
      // If profile fails, we might still have user metadata
      final user = _supabase.auth.currentUser;
      if (user != null) {
          _user = UserModel(
            id: user.id,
            name: user.userMetadata?['name'] ?? 'User',
            email: user.email ?? '',
            role: 'user', // Default
            token: _supabase.auth.currentSession?.accessToken,
          );
          notifyListeners();
      }
    }
  }

  Future<void> logoutSilently() async {
    try {
      await _supabase.auth.signOut();
    } catch (_) {}
    _user = null;
    _error = null;
    notifyListeners();
  }

  /*
  ========================
  UPDATE PROFILE
  ========================
  */
  Future<void> updateProfile(String name, String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not authenticated');

      await _supabase.from('profiles').update({
        'name': name,
        'email': email,
      }).eq('id', user.id);

      // Also update auth email if changed (Note: this requires confirmation)
      if (email != user.email) {
        await _supabase.auth.updateUser(UserAttributes(email: email));
      }

      _user = UserModel(
        id: _user!.id,
        name: name,
        email: email,
        role: _user!.role,
        token: _user!.token,
      );

      print('✅ [AUTH] Profile updated in Supabase');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Profile update failed: $e');
      _error = 'Gagal memperbarui profil: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

