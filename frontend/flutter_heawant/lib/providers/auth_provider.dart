import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/services/api_service.dart';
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

  final ApiService _apiService = ApiService();

  /*
  ========================
  LOGIN - SIMPLIFIED
  ========================
  */
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔐 [AUTH] Login attempt: $email');

      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email dan password harus diisi');
      }

      final data = await _apiService.login(email, password);

      // Check if account is unverified (403 response)
      if (data['error'] != null && data['verification_status'] != null) {
        // This is a 403 response - account not verified
        final message = data['message'] ?? data['error'];
        throw Exception(message);
      }

      // Normal successful login (200 response)
      final token = data['token'] as String;
      final userData = data['user'] as Map<String, dynamic>;

      _user = UserModel(
        id: userData['id'] as int? ?? 0,
        name: userData['name'] as String? ?? 'User',
        email: userData['email'] as String? ?? email,
        role: userData['role']?.toString() ?? 'user',
        token: token,
      );

      await _saveUserData();
      _error = null;
      return false; // Login successful without verification needed
    } catch (e) {
      print('❌ [AUTH] Login failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      _user = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> verifyKTP(
    int userId,
    Uint8List imageBytes,
    String fileName,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🆔 [AUTH] Verifying KTP for User ID: $userId');
      final data = await _apiService.verifyKTP(userId, imageBytes, fileName);

      print('✅ [AUTH] KTP Uploaded successfully');
      _error = null;
      return data;
    } catch (e) {
      print('❌ [AUTH] KTP Verification failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> registerWithKTP({
    required String name,
    required String email,
    required String password,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📝 [AUTH] Register with KTP attempt: $email');

      await _apiService.registerWithKTP(
        name: name,
        email: email,
        password: password,
        imageBytes: imageBytes,
        fileName: fileName,
      );

      print('✅ [AUTH] Registration successful, waiting for admin approval');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Registration & Verification failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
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
  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📝 [AUTH] Register attempt: $email');

      // Basic validation
      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        throw Exception('Semua field harus diisi');
      }

      if (!email.contains('@')) {
        throw Exception('Email tidak valid');
      }

      if (password.length < 6) {
        throw Exception('Password minimal 6 karakter');
      }

      // Call API
      await _apiService.register(name, email, password);

      // Auto login after registration
      final verificationRequired = await login(email, password);

      print(
          '✅ [AUTH] Registration successful. Verification required: $verificationRequired');
      return verificationRequired;
    } catch (e) {
      print('❌ [AUTH] Registration failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      _user = null;
      return false;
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
      await _apiService.logout();
    } catch (e) {
      print('⚠️ [AUTH] API logout failed: $e');
    }

    // Clear user data
    _user = null;
    _error = null;

    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('token');

    notifyListeners();
  }

  /*
  ========================
  CHECK AUTH - Load from storage
  ========================
  */
  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userJson = prefs.getString('user');

    print('🔍 [AUTH] Check auth:');
    print('   - Token exists: ${token != null}');
    print('   - User data exists: ${userJson != null}');

    if (token != null && token.isNotEmpty && userJson != null) {
      try {
        final Map<String, dynamic> userData = json.decode(userJson);

        _user = UserModel(
          id: userData['id'] ?? 0,
          name: userData['name'] ?? 'User',
          email: userData['email'] ?? '',
          role: userData['role'] ?? 'user',
          token: token,
        );

        print('✅ [AUTH] User loaded from storage, verifying token...');

        // Verifikasi token dengan fetch profile terbaru
        await loadUserProfile();
      } catch (e) {
        print('❌ [AUTH] Error during checkAuth: $e');
        if (e.toString().contains('UNAUTHORIZED')) {
          await logoutSilently();
        } else {
          // If it's just a network error, keep the local user
          // so they can see the app offline / try again
        }
      }
    } else {
      _user = null;
      print('⚠️ [AUTH] No saved user data');
    }

    notifyListeners();
  }

  /*
  ========================
  LOAD USER PROFILE (Verify Token)
  ========================
  */
  Future<void> loadUserProfile() async {
    try {
      final profileData = await _apiService.getProfile();

      // Update local user data with fresh data from server
      if (_user != null) {
        _user = UserModel(
          id: profileData['id'] ?? _user!.id,
          name: profileData['name'] ?? _user!.name,
          email: profileData['email'] ?? _user!.email,
          role: profileData['role'] ?? _user!.role,
          token: _user!.token,
        );
        await _saveUserData();
      }
      notifyListeners();
    } catch (e) {
      if (e.toString().contains('UNAUTHORIZED')) {
        print('🚨 [AUTH] Token invalid or expired. Logging out...');
        await logoutSilently();
        throw Exception('UNAUTHORIZED');
      }
      rethrow;
    }
  }

  Future<void> logoutSilently() async {
    _user = null;
    _error = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('token');
    notifyListeners();
  }

  /*
  ========================
  SAVE USER DATA
  ========================
  */
  Future<void> _saveUserData() async {
    if (_user == null) return;

    final prefs = await SharedPreferences.getInstance();

    // Save token
    if (_user!.token != null && _user!.token!.isNotEmpty) {
      await prefs.setString('token', _user!.token!);
    }

    // Save user data as JSON
    final userJson = json.encode({
      'id': _user!.id,
      'name': _user!.name,
      'email': _user!.email,
      'role': _user!.role,
    });

    await prefs.setString('user', userJson);

    print('💾 [AUTH] Data saved to storage:');
    print('   - Name: ${_user!.name}');
    print('   - Email: ${_user!.email}');
    print('   - Role: ${_user!.role}');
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
      await _apiService.updateProfile(name, email);

      _user = UserModel(
        id: _user!.id,
        name: name,
        email: email,
        role: _user!.role,
        token: _user!.token,
      );

      await _saveUserData();
      print('✅ [AUTH] Profile updated');

      _error = null;
    } catch (e) {
      print('❌ [AUTH] Profile update failed: $e');
      _error = 'Gagal memperbarui profil';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
  ========================
  KTP VERIFICATION METHODS
  ========================
  */

  // User submit KTP
  Future<void> submitKTP(Uint8List imageBytes, String fileName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📤 [AUTH] Submitting KTP...');

      await _apiService.submitKTP(imageBytes, fileName);

      print('✅ [AUTH] KTP submitted successfully');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] KTP submission failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin get all verifications
  Future<List<dynamic>> getAllKTPVerifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📋 [AUTH] Getting all KTP verifications...');

      final response = await _apiService.getAllKTPVerifications();

      print('✅ [AUTH] Got ${response.length} verifications');
      _error = null;
      return response;
    } catch (e) {
      print('❌ [AUTH] Failed to get all verifications: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin get pending verifications
  Future<List<dynamic>> getPendingKTPVerifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('📋 [AUTH] Getting pending KTP verifications...');

      final response = await _apiService.getPendingKTPVerifications();

      print('✅ [AUTH] Got ${response.length} pending verifications');
      _error = null;
      return response;
    } catch (e) {
      print('❌ [AUTH] Failed to get pending verifications: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin approve KTP
  Future<void> approveKTPVerification(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('✅ [AUTH] Approving KTP for user $userId...');

      await _apiService.approveKTPVerification(userId);

      print('✅ [AUTH] KTP approved successfully');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Failed to approve KTP: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Admin reject KTP
  Future<void> rejectKTPVerification(int userId, String reason) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('❌ [AUTH] Rejecting KTP for user $userId...');

      await _apiService.rejectKTPVerification(userId, reason);

      print('✅ [AUTH] KTP rejected successfully');
      _error = null;
    } catch (e) {
      print('❌ [AUTH] Failed to reject KTP: $e');
      _error = e.toString().replaceAll('Exception: ', '');
      rethrow;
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
