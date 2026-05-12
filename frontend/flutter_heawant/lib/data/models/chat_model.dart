import 'dart:typed_data';

class ChatMessage {
  final int id;
  final int? orderId;
  final String senderId;
  final String receiverId;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final bool isMe;
  final String? senderName;
  final String? senderRole;
  final String? imageUrl;
  final Uint8List? imageBytes;

  ChatMessage({
    required this.id,
    this.orderId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.isMe,
    this.senderName,
    this.senderRole,
    this.imageUrl,
    this.imageBytes,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, String currentUserId) {
    final senderId = (json['sender_id'] ?? json['senderId'] ?? '').toString();
    final isMe = senderId == currentUserId;

    final senderName = json['sender_name']?.toString() ??
        json['senderName']?.toString() ??
        json['name']?.toString() ??
        (isMe ? 'Anda' : 'Admin');

    final senderRole = json['sender_role']?.toString() ??
        json['role']?.toString() ??
        'user';

    return ChatMessage(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? json['orderId'],
      senderId: senderId,
      receiverId: (json['receiver_id'] ?? json['receiverId'] ?? '').toString(),
      message: json['message']?.toString() ?? '',
      isRead: json['is_read'] ?? json['isRead'] ?? false,
      createdAt: DateTime.parse(json['created_at']?.toString() ??
          json['createdAt']?.toString() ??
          DateTime.now().toIso8601String()),
      isMe: isMe,
      senderName: senderName,
      senderRole: senderRole,
      imageUrl: json['image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'sender_name': senderName,
      'sender_role': senderRole,
      'image_url': imageUrl,
    };
  }

  // Helper method untuk mendapatkan nama yang akan ditampilkan
  String get displayName {
    if (isMe) return 'Anda';
    if (senderRole == 'admin') return 'Admin';
    return senderName ?? 'Pengguna';
  }

  // Helper untuk menentukan apakah pengirim adalah admin
  bool get isAdminMessage => senderRole == 'admin';

  @override
  String toString() {
    return 'ChatMessage(id: $id, senderId: $senderId, senderName: $senderName, role: $senderRole, isMe: $isMe, message: $message)';
  }
}

// Model untuk chat user (list di admin)
class ChatUser {
  final String userId;
  final String userName;
  final String userEmail;
  final String? lastMessage;
  final int? unreadCount;

  ChatUser({
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.lastMessage,
    this.unreadCount,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      userId: (json['user_id'] ?? json['id'] ?? '').toString(),
      userName: (json['user_name'] ?? json['name'] ?? '').toString(),
      userEmail: (json['user_email'] ?? json['email'] ?? '').toString(),
      lastMessage: json['last_message'],
      unreadCount: json['unread_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'user_name': userName,
      'user_email': userEmail,
      'last_message': lastMessage,
      'unread_count': unreadCount,
    };
  }

  String getInitials() {
    final names = userName.split(' ');
    if (names.length > 1) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return userName.isNotEmpty ? userName[0].toUpperCase() : 'U';
  }

  @override
  String toString() {
    return 'ChatUser(userId: $userId, userName: $userName, email: $userEmail)';
  }
}

// Response model untuk admin chats
class AdminChatsResponse {
  bool success;
  List<ChatUser> data;

  AdminChatsResponse({
    required this.success,
    required this.data,
  });

  factory AdminChatsResponse.fromJson(Map<String, dynamic> json) {
    final dataList = (json['data'] as List<dynamic>?)
            ?.map((item) => ChatUser.fromJson(item))
            .toList() ??
        [];

    return AdminChatsResponse(
      success: json['success'] ?? false,
      data: dataList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data.map((user) => user.toJson()).toList(),
    };
  }
}
