import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/chat_model.dart';
import '../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../services/cloudinary_service.dart';

class ChatProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;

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

  // Current user ID
  String? _currentUserId;
  // Admin ID (This should probably be the real admin UUID from Supabase)
  // For now, let's assume we can find admin by role in profiles
  // Removed fallbackAdminId - must have valid admin from database

  // Realtime subscription
  RealtimeChannel? _userChatSubscription;
  RealtimeChannel? _adminChatSubscription;

  // Getters
  List<ChatMessage> get userMessages => _userMessages;
  List<ChatUser> get chatUsers => _chatUsers;
  List<ChatMessage> get adminMessages => _adminMessages;
  bool get userLoading => _userLoading;
  bool get adminLoading => _adminLoading;
  bool get userSending => _userSending;
  bool get adminSending => _adminSending;
  int? get currentOrderId => _currentOrderId;
  String? get currentUserId => _currentUserId;
  String? get adminIdConst => null; // Tidak ada fallback, harus query dari database

  @override
  void dispose() {
    _userChatSubscription?.unsubscribe();
    _adminChatSubscription?.unsubscribe();
    super.dispose();
  }

  // ====================== USER SIDE METHODS ======================

  Future<void> loadUserChats({int? orderId, required BuildContext context}) async {
    try {
      print('🔍 [ChatProvider] loadUserChats (Supabase)');
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user == null) {
        throw Exception('Silakan login terlebih dahulu');
      }
      _currentUserId = authProvider.user!.id;

      _userLoading = true;
      _currentOrderId = orderId;
      notifyListeners();

      // Fetch messages from Supabase
      var query = _supabase.from('chats').select();
      
      // Filter by sender or receiver being the current user
      // AND receiver or sender being admin (or just all chats involving the user)
      query = query.or('sender_id.eq.$_currentUserId,receiver_id.eq.$_currentUserId');
      
      if (orderId != null) {
        query = query.eq('order_id', orderId);
      }

      final List<dynamic> data = await query.order('created_at', ascending: true);
      
      _userMessages = data.map((json) => ChatMessage.fromJson(json, _currentUserId!)).toList();
      _userLoading = false;
      notifyListeners();

      // Setup Realtime
      _setupUserRealtime(orderId);

    } catch (e) {
      print('❌ ERROR in loadUserChats: $e');
      _userLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void _setupUserRealtime(int? orderId) {
    _userChatSubscription?.unsubscribe();
    
    _userChatSubscription = _supabase
        .channel('public:chats:user:$_currentUserId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chats',
          callback: (payload) {
            final newRecord = payload.newRecord;
            if ((newRecord['sender_id'] == _currentUserId || newRecord['receiver_id'] == _currentUserId) &&
                (orderId == null || newRecord['order_id'] == orderId)) {
              
              final newMessage = ChatMessage.fromJson(newRecord, _currentUserId!);
              
              // Only add if not already in list (avoid duplicates from optimistic UI)
              if (!_userMessages.any((m) => m.id == newMessage.id)) {
                _userMessages.add(newMessage);
                notifyListeners();
              }
            }
          },
        )
        .subscribe();
  }

  Future<void> sendUserMessage(String message,
      {int? orderId,
      String? imagePath,
      Uint8List? imageBytes,
      String? fileName}) async {
    if (_currentUserId == null) {
      throw Exception('User ID tidak ditemukan');
    }

    try {
      _userSending = true;
      notifyListeners();

      print('📤 [ChatProvider] Sending user message to Supabase');

      String? imageUrl;
      if (imageBytes != null) {
        // Validasi ukuran file (max 5MB)
        if (!CloudinaryService.validateFileSize(imageBytes, null)) {
          throw Exception(CloudinaryService.getFileSizeError(imageBytes));
        }
        
        try {
          // Upload ke Cloudinary
          imageUrl = await CloudinaryService.uploadImage(
            imageBytes,
            folder: 'heawant_chat_file',
            fileName: fileName,
          );
        } catch (uploadError) {
          print('⚠️ Cloudinary upload failed: $uploadError');
          // Continue without image if upload fails
          imageUrl = null;
        }
      }

      // Get Admin ID (for now we target a specific admin or the first admin found)
      // Ideally, there's a better way to route this
      final adminProfile = await _supabase.from('profiles').select('id').eq('role', 'admin').limit(1).maybeSingle();
      final targetAdminId = adminProfile?['id'];

      if (targetAdminId == null) {
        throw Exception('Admin tidak ditemukan. Silakan hubungi administrator.');
      }

      await _supabase.from('chats').insert({
        'sender_id': _currentUserId,
        'receiver_id': targetAdminId,
        'order_id': orderId,
        'message': message,
        'image_url': imageUrl,
        'is_read': false,
      });

      _userSending = false;
      notifyListeners();
    } catch (e) {
      print('❌ ERROR sending message: $e');
      _userSending = false;
      notifyListeners();
      rethrow;
    }
  }

  // ====================== ADMIN SIDE METHODS ======================

  Future<void> loadChatUsers(BuildContext context) async {
    try {
      print('👥 [ChatProvider] Loading chat users (Supabase)...');

      _adminLoading = true;
      notifyListeners();

      // In Supabase, we can list distinct users who have sent messages or had profiles
      // For simplicity, let's load all profiles with role 'user'
      final List<dynamic> profiles = await _supabase
          .from('profiles')
          .select()
          .eq('role', 'user')
          .order('name');

      _chatUsers = profiles.map((p) => ChatUser(
        userId: p['id'],
        userName: p['name'] ?? 'User',
        userEmail: p['email'] ?? '',
      )).toList();

      _adminLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ ERROR loading chat users: $e');
      _adminLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadAdminUserChats(String userId,
      {int? orderId, required BuildContext context}) async {
    try {
      print('💬 [ChatProvider] loadAdminUserChats (Supabase) for $userId');
      
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (!authProvider.isAdmin) {
        throw Exception('Akses ditolak.');
      }
      _currentUserId = authProvider.user!.id;

      _adminLoading = true;
      notifyListeners();

      var query = _supabase.from('chats').select();
      
      // Filter for conversation between admin and this user
      query = query.or('sender_id.eq.$userId,receiver_id.eq.$userId');
      
      if (orderId != null) {
        query = query.eq('order_id', orderId);
      }

      final List<dynamic> data = await query.order('created_at', ascending: true);

      _adminMessages = data.map((json) => ChatMessage.fromJson(json, _currentUserId!)).toList();
      _adminLoading = false;
      notifyListeners();

      _setupAdminRealtime(userId, orderId);

    } catch (e) {
      print('❌ ERROR in loadAdminUserChats: $e');
      _adminLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void _setupAdminRealtime(String userId, int? orderId) {
    _adminChatSubscription?.unsubscribe();
    
    _adminChatSubscription = _supabase
        .channel('public:chats:admin:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chats',
          callback: (payload) {
            final newRecord = payload.newRecord;
            if ((newRecord['sender_id'] == userId || newRecord['receiver_id'] == userId) &&
                (orderId == null || newRecord['order_id'] == orderId)) {
              
              final newMessage = ChatMessage.fromJson(newRecord, _currentUserId!);
              
              if (!_adminMessages.any((m) => m.id == newMessage.id)) {
                _adminMessages.add(newMessage);
                notifyListeners();
              }
            }
          },
        )
        .subscribe();
  }

  Future<void> sendAdminReply(String userId, String message,
      {int? orderId,
      String? imagePath,
      Uint8List? imageBytes,
      String? fileName}) async {
    try {
      _adminSending = true;
      notifyListeners();

      print('📤 [ChatProvider] Sending admin reply (Supabase)');

      String? imageUrl;
      // Image upload ke Cloudinary dengan limit 5MB
      if (imageBytes != null) {
        // Validasi ukuran file (max 5MB)
        if (!CloudinaryService.validateFileSize(imageBytes, null)) {
          throw Exception(CloudinaryService.getFileSizeError(imageBytes));
        }
        
        try {
          imageUrl = await CloudinaryService.uploadImage(
            imageBytes,
            folder: 'chat_images',
            fileName: fileName,
          );
        } catch (uploadError) {
          print('⚠️ Cloudinary upload failed: $uploadError');
          imageUrl = null;
        }
      }

      await _supabase.from('chats').insert({
        'sender_id': _currentUserId,
        'receiver_id': userId,
        'order_id': orderId,
        'message': message,
        'image_url': imageUrl,
        'is_read': false,
      });

      _adminSending = false;
      notifyListeners();
    } catch (e) {
      print('❌ ERROR sending admin reply: $e');
      _adminSending = false;
      notifyListeners();
      rethrow;
    }
  }

  // ====================== HELPER METHODS ======================

  void clearAdminMessages() {
    _adminMessages.clear();
    _adminChatSubscription?.unsubscribe();
    notifyListeners();
  }

  void clearUserMessages() {
    _userMessages.clear();
    _userChatSubscription?.unsubscribe();
    notifyListeners();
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
}

