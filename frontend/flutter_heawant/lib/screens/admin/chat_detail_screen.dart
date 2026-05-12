import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/chat_provider.dart';
import '../../data/models/chat_model.dart';

class AdminChatDetailScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final String userEmail;
  final int? orderId;

  const AdminChatDetailScreen({
    Key? key,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.orderId,
  }) : super(key: key);

  @override
  _AdminChatDetailScreenState createState() => _AdminChatDetailScreenState();
}

class _AdminChatDetailScreenState extends State<AdminChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isLoading = false;
  bool _isSending = false;
  int? _selectedOrderId;
  File? _selectedImage;
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChats();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadChats() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);

      await chatProvider.loadAdminUserChats(
        widget.userId,
        orderId: _selectedOrderId ?? widget.orderId,
        context: context,
      );

      _scrollToBottom();
    } catch (e) {
      _showErrorSnackBar('Gagal memuat chat: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      if (kIsWeb) {
        // Web: Read as bytes
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _selectedImageName = image.name;
        });
      } else {
        // Mobile: Use file path
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    }
  }

  void _clearSelectedImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _selectedImageName = null;
    });
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if ((message.isEmpty &&
            _selectedImage == null &&
            _selectedImageBytes == null) ||
        _isSending) return;

    setState(() {
      _isSending = true;
    });

    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);

      // Save temp refs before clearing
      final imagePath = _selectedImage?.path;
      final imageBytes = _selectedImageBytes;
      final fileName = _selectedImageName;

      _messageController.clear();
      _selectedImage = null;
      _selectedImageBytes = null;
      _selectedImageName = null;
      _focusNode.unfocus();

      await chatProvider.sendAdminReply(
        widget.userId,
        message,
        orderId: _selectedOrderId ?? widget.orderId,
        imagePath: imagePath,
        imageBytes: imageBytes,
        fileName: fileName,
      );

      await _loadChats();
    } catch (e) {
      _showErrorSnackBar('Gagal mengirim pesan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showErrorSnackBar(String message) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: theme.colorScheme.onError),
        ),
        backgroundColor: theme.colorScheme.error,
      ),
    );
  }

  bool _isAdminMessage(ChatMessage message) {
    // Admin is message with senderRole 'admin' 
    // or if senderId matches our current user ID (if we are admin)
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    final isAdmin = message.senderRole == 'admin' || 
                   message.senderId == chatProvider.adminIdConst ||
                   message.senderId == chatProvider.currentUserId;

    return isAdmin;
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // ✅ Gunakan fungsi yang sudah diperbaiki
    final isFromAdmin = _isAdminMessage(message);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        // Admin di KANAN, User di KIRI
        mainAxisAlignment:
            isFromAdmin ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          // Avatar USER (KIRI)
          if (!isFromAdmin)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDarkMode ? Color(0xFF004D40) : Colors.green[100],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(
                  widget.userName.substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    color: isDarkMode ? Color(0xFF80CBC4) : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (!isFromAdmin) const SizedBox(width: 8),

          // Bubble pesan
          Flexible(
            child: Column(
              crossAxisAlignment: isFromAdmin
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Nama pengirim
                if (!isFromAdmin)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      widget.userName,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ),

                // Label "Admin"
                if (isFromAdmin)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Admin',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                // Badge order
                if (message.orderId != null && message.orderId != 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: theme.colorScheme.secondary.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shopping_cart,
                            size: 10,
                            color: theme.colorScheme.secondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Order #${message.orderId}',
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Bubble pesan
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isFromAdmin
                        ? theme.colorScheme.primary
                        : isDarkMode
                            ? Color(0xFF2C2C2C)
                            : Colors.grey[200],
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(isFromAdmin ? 12 : 4),
                      bottomRight: Radius.circular(isFromAdmin ? 4 : 12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: isFromAdmin
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      if (message.imageUrl != null &&
                          message.imageUrl!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.6,
                                maxHeight: 250,
                              ),
                              child: message.imageUrl!.startsWith('http') ||
                                      message.imageUrl!.startsWith('/')
                                  ? CachedNetworkImage(
                                      imageUrl: message.imageUrl!
                                              .startsWith('http')
                                          ? message.imageUrl!
                                          : '${AppConstants.baseUrl}${message.imageUrl}',
                                      placeholder: (context, url) => Container(
                                        width: 200,
                                        height: 200,
                                        color: Colors.grey[200],
                                        child: Center(
                                            child: CircularProgressIndicator()),
                                      ),
                                      errorWidget: (context, url, error) {
                                        print('❌ Error loading admin chat image: $error, URL: $url');
                                        return Container(
                                          color: Colors.grey[300],
                                          height: 150,
                                          width: 200,
                                          child: Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.error, color: Colors.red),
                                                SizedBox(height: 4),
                                                Text('Gagal memuat gambar', style: TextStyle(fontSize: 10)),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(message.imageUrl!),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                          ),
                        ),
                      if (message.message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          child: Text(
                            message.message,
                            style: TextStyle(
                              color: isFromAdmin
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Waktu dan status
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('HH:mm').format(message.createdAt),
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    if (isFromAdmin)
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Icon(
                          message.isRead ? Icons.done_all : Icons.done,
                          size: 12,
                          color: message.isRead
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Avatar ADMIN (KANAN)
          if (isFromAdmin) const SizedBox(width: 8),
          if (isFromAdmin)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? theme.colorScheme.primary.withOpacity(0.3)
                    : theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.support_agent,
                size: 20,
                color: theme.colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 60,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada pesan',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Mulai percakapan dengan ${widget.userName}',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    final theme = Theme.of(context);

    return Center(
      child: CircularProgressIndicator(
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildChatHeader() {
    final theme = Theme.of(context);
    final chatProvider = Provider.of<ChatProvider>(context);

    final orderIds = chatProvider.adminMessages
        .where((msg) => msg.orderId != null && msg.orderId != 0)
        .map((msg) => msg.orderId!)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final options = [
      {'id': null, 'name': 'Semua Chat'},
      ...orderIds.map((id) => {'id': id, 'name': 'Order #$id'}),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    widget.userName.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.userName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      widget.userEmail,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (options.length > 1) ...[
            const SizedBox(height: 12),
            Text(
              'Filter Chat:',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int?>(
                  value: _selectedOrderId ?? widget.orderId,
                  isExpanded: true,
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: theme.colorScheme.onSurface,
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.colorScheme.onSurface,
                  ),
                  dropdownColor: theme.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  items: options.map((option) {
                    return DropdownMenuItem<int?>(
                      value: option['id'] as int?,
                      child: Text(
                        option['name'] as String,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedOrderId = newValue;
                    });
                    _loadChats();
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputField() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final chatProvider = Provider.of<ChatProvider>(context);

    return Column(
      children: [
        if (_selectedImage != null || _selectedImageBytes != null)
          Container(
            padding: EdgeInsets.all(8),
            color: theme.cardColor,
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _selectedImage != null
                          ? Image.file(
                              _selectedImage!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Image.memory(
                              _selectedImageBytes!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _clearSelectedImage,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child:
                              Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 8),
                Text('Gambar terpilih', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(
              top: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.image, color: theme.colorScheme.primary),
                onPressed: _pickImage,
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  focusNode: _focusNode,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Ketik pesan untuk ${widget.userName}...',
                    hintStyle: TextStyle(
                      color: theme.hintColor,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor:
                        isDarkMode ? Color(0xFF2C2C2C) : Color(0xFFF5F5F5),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary,
                ),
                child: IconButton(
                  icon: _isSending || chatProvider.adminSending
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: theme.colorScheme.onPrimary,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(Icons.send,
                          color: theme.colorScheme.onPrimary, size: 20),
                  onPressed: (_isSending || chatProvider.adminSending)
                      ? null
                      : _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.userName,
              style: TextStyle(
                fontSize: 16,
                color: theme.appBarTheme.foregroundColor,
              ),
            ),
            Text(
              widget.userEmail,
              style: TextStyle(
                fontSize: 12,
                color: theme.appBarTheme.foregroundColor?.withOpacity(0.7),
              ),
            ),
          ],
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadChats,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildChatHeader(),
          Expanded(
            child: _isLoading && chatProvider.adminMessages.isEmpty
                ? _buildLoadingState()
                : chatProvider.adminMessages.isEmpty
                    ? RefreshIndicator(
                        onRefresh: _loadChats,
                        color: theme.colorScheme.primary,
                        backgroundColor: theme.cardColor,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: _buildEmptyState(),
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadChats,
                        color: theme.colorScheme.primary,
                        backgroundColor: theme.cardColor,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.only(top: 8),
                          itemCount: chatProvider.adminMessages.length,
                          itemBuilder: (context, index) {
                            final message = chatProvider.adminMessages[index];
                            return _buildMessageBubble(message);
                          },
                        ),
                      ),
          ),
          _buildInputField(),
        ],
      ),
    );
  }
}
