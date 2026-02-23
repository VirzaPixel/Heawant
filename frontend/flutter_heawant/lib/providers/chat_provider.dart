import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/chat_model.dart';
import '../data/services/api_service.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'dart:math';

class ChatProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // State untuk user side
  List<ChatMessage> _userMessages = [];
  bool _userLoading = false;
  bool _userSending = false;
  int? _currentOrderId;

  // State untuk admin side
  List<ChatUser> _chatUsers = [];
  List<ChatMessage> _adminMessages = [];
  bool _adminLoading = false;
  bool _adminSending = false;

  // Current user ID (dari auth provider)
  int? _currentUserId;
  // Admin ID (hardcode untuk development)
  static const int adminId = 1;

  // Getters
  List<ChatMessage> get userMessages => _userMessages;
  List<ChatUser> get chatUsers => _chatUsers;
  List<ChatMessage> get adminMessages => _adminMessages;
  bool get userLoading => _userLoading;
  bool get adminLoading => _adminLoading;
  bool get userSending => _userSending;
  bool get adminSending => _adminSending;
  int? get currentOrderId => _currentOrderId;
  int? get currentUserId => _currentUserId;
  int get adminIdConst => adminId;

  // Set current user ID dari auth provider
  void setCurrentUserId(int userId) {
    _currentUserId = userId;
    print('✅ ChatProvider: Set currentUserId to $userId');
    notifyListeners();
  }

  // ====================== USER SIDE METHODS ======================

  Future<void> loadUserChats(
      {int? orderId, required BuildContext context}) async {
    try {
      print('🔍 [ChatProvider] loadUserChats START');
      print('🔍 Order ID: $orderId');

      // 1. Dapatkan user ID dari AuthProvider
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      print('🔍 AuthProvider user: ${authProvider.user?.toJson()}');
      print('🔍 AuthProvider isAuthenticated: ${authProvider.isAuthenticated}');
      print('🔍 AuthProvider user ID: ${authProvider.user?.id}');

      if (authProvider.user == null) {
        print('❌ ERROR: AuthProvider user is null');
        throw Exception('Silakan login terlebih dahulu');
      }

      if (authProvider.user!.id == 0) {
        print('⚠️ WARNING: User ID is 0, checking SharedPreferences...');
        await _getUserIdFromSharedPreferences();
      } else {
        _currentUserId = authProvider.user!.id;
      }

      print('✅ Final currentUserId: $_currentUserId');

      if (_currentUserId == null || _currentUserId == 0) {
        throw Exception('User ID tidak valid. Silakan login ulang.');
      }

      // 2. Load chats
      _userLoading = true;
      notifyListeners();

      _currentOrderId = orderId;
      final orderIdParam = orderId ?? 0;

      print(
          '📥 Loading chats for order: $orderIdParam, userId: $_currentUserId');

      final messages = await _apiService.getUserChats(
        orderId: orderIdParam,
        currentUserId: _currentUserId!,
      );

      print('✅ Successfully loaded ${messages.length} messages');

      // Debug each message
      for (var msg in messages) {
        print(
            '📝 Message ${msg.id}: sender=${msg.senderId}, isMe=${msg.isMe}, text="${msg.message.substring(0, min(msg.message.length, 30))}..."');
      }

      _userMessages = messages;
      _userLoading = false;
      notifyListeners();

      print('🔍 [ChatProvider] loadUserChats COMPLETE');
    } catch (e) {
      print('❌ ERROR in loadUserChats: $e');
      _userLoading = false;
      notifyListeners();

      if (e.toString().contains('UNAUTHORIZED')) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.logoutSilently();
      }

      rethrow;
    }
  }

  Future<void> sendUserMessage(String message,
      {int? orderId,
      String? imagePath,
      Uint8List? imageBytes,
      String? fileName}) async {
    if (_currentUserId == null || _currentUserId == 0) {
      throw Exception('User ID tidak ditemukan');
    }

    try {
      _userSending = true;
      notifyListeners();

      print('📤 [ChatProvider] Sending user message');

      // Add temporary message
      final tempMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch,
        orderId: orderId,
        senderId: _currentUserId!,
        receiverId: adminId,
        message: message,
        isRead: false,
        createdAt: DateTime.now(),
        isMe: true,
        imageUrl: imagePath, // Use local path temporarily (Mobile)
        imageBytes: imageBytes, // Use bytes temporarily (Web)
      );

      _userMessages.add(tempMessage);
      notifyListeners();

      // Send to server
      await _apiService.sendUserMessage(
        message: message,
        orderId: orderId,
        imagePath: imagePath,
        imageBytes: imageBytes,
        fileName: fileName,
      );

      print('✅ Message sent successfully');

      _userSending = false;
      notifyListeners();
    } catch (e) {
      // Remove temporary message if failed
      _userMessages.removeWhere(
          (msg) => msg.id == DateTime.now().millisecondsSinceEpoch);
      print('❌ ERROR sending message: $e');
      _userSending = false;
      notifyListeners();
      rethrow;
    }
  }

  // ====================== ADMIN SIDE METHODS ======================

  Future<void> loadChatUsers(BuildContext context) async {
    try {
      print('👥 [ChatProvider] Loading chat users...');

      _adminLoading = true;
      notifyListeners();

      final users = await _apiService.getChatUsers();
      _chatUsers = users;

      print('✅ Loaded ${users.length} chat users');

      _adminLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ ERROR loading chat users: $e');
      _adminLoading = false;
      notifyListeners();

      if (e.toString().contains('UNAUTHORIZED')) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.logoutSilently();
      }

      rethrow;
    }
  }

  Future<void> loadAdminUserChats(int userId,
      {int? orderId, required BuildContext context}) async {
    try {
      print('💬 [ChatProvider] loadAdminUserChats START');
      print('💬 Target User ID: $userId');
      print('💬 Order ID: $orderId');

      // Verify admin access
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      print('💬 Current user role: ${authProvider.user?.role}');
      print('💬 Is admin: ${authProvider.isAdmin}');

      if (!authProvider.isAdmin) {
        throw Exception(
            'Akses ditolak. Hanya admin yang bisa mengakses chat user.');
      }

      _adminLoading = true;
      notifyListeners();

      print('💬 Fetching messages from API...');

      final messages = await _apiService.getAdminUserChats(
        userId: userId,
        orderId: orderId,
        currentAdminId: adminId,
      );

      print('✅ Loaded ${messages.length} messages for user $userId');

      // Debug messages
      for (var msg in messages) {
        print(
            '💬 Message ${msg.id}: sender=${msg.senderId}, isMe=${msg.isMe}, order=${msg.orderId}');
      }

      _adminMessages = messages;
      _adminLoading = false;
      notifyListeners();

      print('💬 [ChatProvider] loadAdminUserChats COMPLETE');
    } catch (e) {
      print('❌ ERROR in loadAdminUserChats: $e');
      _adminLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> sendAdminReply(int userId, String message,
      {int? orderId,
      String? imagePath,
      Uint8List? imageBytes,
      String? fileName}) async {
    try {
      _adminSending = true;
      notifyListeners();

      print('📤 [ChatProvider] Sending admin reply');

      // Add temporary message
      final tempMessage = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch,
        orderId: orderId,
        senderId: adminId,
        receiverId: userId,
        message: message,
        isRead: false,
        createdAt: DateTime.now(),
        isMe: true,
        imageUrl: imagePath, // Use local path temporarily (Mobile)
        imageBytes: imageBytes, // Use bytes temporarily (Web)
      );

      _adminMessages.add(tempMessage);
      notifyListeners();

      // Send to server
      await _apiService.sendAdminReply(
        userId: userId,
        message: message,
        orderId: orderId,
        imagePath: imagePath,
        imageBytes: imageBytes,
        fileName: fileName,
      );

      print('✅ Admin reply sent successfully');

      _adminSending = false;
      notifyListeners();
    } catch (e) {
      // Remove temporary message
      _adminMessages.removeWhere(
          (msg) => msg.id == DateTime.now().millisecondsSinceEpoch);
      print('❌ ERROR sending admin reply: $e');
      _adminSending = false;
      notifyListeners();
      rethrow;
    }
  }

  // ====================== HELPER METHODS ======================

  Future<void> _getUserIdFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');

      if (userJson != null && userJson.isNotEmpty) {
        final userData = json.decode(userJson) as Map<String, dynamic>;
        final userId = userData['id'];

        if (userId != null && userId > 0) {
          _currentUserId = userId as int;
          print('🔄 Got userId from SharedPreferences: $_currentUserId');
          return;
        }
      }

      final token = prefs.getString('token');
      if (token != null) {
        print('🔄 Token exists but no user data');
      }
    } catch (e) {
      print('🔄 ERROR getting userId from SharedPreferences: $e');
    }
  }

  void clearAdminMessages() {
    _adminMessages.clear();
    notifyListeners();
  }

  void clearUserMessages() {
    _userMessages.clear();
    notifyListeners();
  }

  bool isCurrentUserAdmin() {
    return _currentUserId == adminId;
  }

  String formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Kemarin ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  // Debug method
  void printDebugInfo() {
    print('=== CHAT PROVIDER DEBUG ===');
    print('Current User ID: $_currentUserId');
    print('Admin ID: $adminId');
    print('User Messages: ${_userMessages.length}');
    print('Admin Messages: ${_adminMessages.length}');
    print('Chat Users: ${_chatUsers.length}');
    print('===========================');
  }
}
