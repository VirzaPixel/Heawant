import 'dart:typed_data'; // Add for Uint8List
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/chat_provider.dart';
import '../../data/models/chat_model.dart';

class UserChatScreen extends StatefulWidget {
  final int? orderId;

  const UserChatScreen({Key? key, this.orderId}) : super(key: key);

  @override
  _UserChatScreenState createState() => _UserChatScreenState();
}

class _UserChatScreenState extends State<UserChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _picker =
      ImagePicker(); // Pindahkan ke sini jika sebelumnya bermasalah

  bool _isLoading = false;
  bool _isSending = false;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes; // For Web compatibility

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Langsung load, ChatProvider akan auto-detect user_id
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

    print('📥 Loading chats...');

    setState(() {
      _isLoading = true;
    });

    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);

      // Kirim context ke ChatProvider untuk auto-detect
      await chatProvider.loadUserChats(
        orderId: widget.orderId,
        context: context,
      );

      _scrollToBottom();

      print('✅ Chats loaded successfully');
    } catch (e) {
      print('❌ ERROR loading chats: $e');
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
      // Validasi Ekstensi File
      final String extension = image.name.split('.').last.toLowerCase();
      final allowedExtensions = [
        'jpg',
        'jpeg',
        'png',
        'webp',
        'heic',
        'bmp',
        'gif'
      ];

      if (!allowedExtensions.contains(extension)) {
        _showErrorSnackBar(
            'Format file tidak didukung. Gunakan: ${allowedExtensions.join(", ")}');
        return;
      }

      final bytes = await image.readAsBytes();

      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    }
  }

  void _clearSelectedImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
    });
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if ((message.isEmpty && _selectedImage == null) || _isSending) return;

    setState(() {
      _isSending = true;
    });

    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      // final imagePath = _selectedImage?.path; // Deprecated for universal support

      final bytes = _selectedImageBytes;
      final fileName = _selectedImage?.name ?? 'image.jpg';

      _messageController.clear();
      _selectedImage = null;
      _selectedImageBytes = null;
      _focusNode.unfocus();

      await chatProvider.sendUserMessage(
        message,
        orderId: widget.orderId,
        imageBytes: bytes,
        fileName: fileName,
      );

      await Future.delayed(Duration(milliseconds: 500));
      await _loadChats();
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.contains('cloud_name is disabled')) {
        errorMsg = 'Cloudinary belum aktif. Verifikasi email atau hubungi support Cloudinary.';
      } else if (errorMsg.contains('401')) {
        errorMsg = 'Upload gagal: Periksa CLOUDINARY_CLOUD_NAME dan CLOUDINARY_UPLOAD_PRESET di .env';
      } else if (errorMsg.contains('Ukuran file')) {
        errorMsg = e.toString(); // Gunakan pesan asli untuk ukuran file
      }
      _showErrorSnackBar(errorMsg);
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
        duration: Duration(seconds: 3),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Tentukan jika pengirim adalah admin
    final isAdmin = message.isAdminMessage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment:
            message.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          // Avatar untuk pesan DARI pengirim lain (bukan saya)
          if (!message.isMe)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isAdmin
                    ? (isDarkMode ? Color(0xFF004D40) : Colors.green[100])
                    : (isDarkMode ? Color(0xFF424242) : Colors.grey[300]),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                isAdmin ? Icons.support_agent : Icons.person,
                size: 20,
                color: isAdmin
                    ? (isDarkMode ? Color(0xFF80CBC4) : Colors.green)
                    : (isDarkMode ? Colors.grey[300] : Colors.grey[600]),
              ),
            ),
          if (!message.isMe) const SizedBox(width: 8),

          // Bubble pesan
          Flexible(
            child: Column(
              crossAxisAlignment: message.isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Label pengirim dengan nama sebenarnya
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    message
                        .displayName, // Pakai displayName yang sudah diperbaiki
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: message.isMe
                          ? theme.colorScheme.primary
                          : (isAdmin
                              ? (isDarkMode
                                  ? Color(0xFF4DB6AC)
                                  : Colors.green[700])
                              : theme.colorScheme.onSurface.withOpacity(0.7)),
                    ),
                  ),
                ),

                // Bubble pesan
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.7,
                  ),
                  padding:
                      const EdgeInsets.all(4), // Smaller padding for images
                  decoration: BoxDecoration(
                    color: message.isMe
                        ? theme.colorScheme.primary
                        : (isAdmin
                            ? (isDarkMode
                                ? Color(0xFF1A237E)
                                : Color(0xFFE3F2FD))
                            : (isDarkMode
                                ? Color(0xFF2C2C2C)
                                : Colors.grey[200])),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                        print('❌ Error loading chat image: $error, URL: $url');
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
                                                Text('Gagal memuat', style: TextStyle(fontSize: 10)),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      fit: BoxFit.cover,
                                    )
                                  : (message.imageBytes != null
                                      ? Image.memory(
                                          message.imageBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          color: Colors.grey[300],
                                          height: 150,
                                          width: 200,
                                          child: Center(
                                              child: Icon(Icons.broken_image)),
                                        )),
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
                              color: message.isMe
                                  ? theme.colorScheme.onPrimary
                                  : (isAdmin
                                      ? (isDarkMode
                                          ? Color(0xFFC5CAE9)
                                          : Color(0xFF0D47A1))
                                      : theme.colorScheme.onSurface),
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
                    if (message.isMe)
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

          // Avatar untuk pesan DARI saya (user)
          if (message.isMe) const SizedBox(width: 8),
          if (message.isMe)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? theme.colorScheme.primary.withOpacity(0.3)
                    : Colors.blue[100],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.person,
                  size: 20,
                  color: isDarkMode ? theme.colorScheme.primary : Colors.blue),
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
          Icon(Icons.chat_bubble_outline,
              size: 80, color: theme.colorScheme.onSurface.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Belum ada pesan',
            style: TextStyle(
              fontSize: 18,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.orderId != null
                ? 'Mulai chat untuk konfirmasi Order #${widget.orderId}'
                : 'Mulai percakapan dengan admin',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'Memuat percakapan...',
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBanner() {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(12),
      color:
          isDarkMode ? Color(0xFF004D40).withOpacity(0.3) : Color(0xFFE3F2FD),
      child: Row(
        children: [
          Icon(Icons.info_outline,
              size: 18,
              color: isDarkMode ? Color(0xFF80CBC4) : Color(0xFF2196F3)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.orderId != null
                  ? 'Gunakan chat ini untuk konfirmasi Order #${widget.orderId} atau tanya hal lain'
                  : 'Gunakan chat ini untuk tanya hal lain dengan admin',
              style: TextStyle(
                fontSize: 13,
                color: isDarkMode ? Color(0xFF80CBC4) : Color(0xFF2196F3),
              ),
            ),
          ),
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
        if (_selectedImage != null)
          Container(
            padding: EdgeInsets.all(8),
            color: theme.cardColor,
            child: Row(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _selectedImageBytes != null
                          ? Image.memory(
                              _selectedImageBytes!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Container(),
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
                    hintText: widget.orderId != null
                        ? 'Tulis pesan konfirmasi...'
                        : 'Tulis pesan untuk admin...',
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
                  icon: _isSending || chatProvider.userSending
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
                  onPressed: (_isSending || chatProvider.userSending)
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
        title: Text(
          widget.orderId != null
              ? 'Chat Order #${widget.orderId}'
              : 'Chat dengan Admin',
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadChats,
            tooltip: 'Refresh chat',
          ),
        ],
      ),
      body: Column(
        children: [
          // Info banner
          _buildChatBanner(),

          // Messages area
          Expanded(
            child: _isLoading && chatProvider.userMessages.isEmpty
                ? _buildLoadingState()
                : chatProvider.userMessages.isEmpty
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
                          itemCount: chatProvider.userMessages.length,
                          itemBuilder: (context, index) {
                            final message = chatProvider.userMessages[index];
                            return _buildMessageBubble(message);
                          },
                        ),
                      ),
          ),

          // Input field
          _buildInputField(),
        ],
      ),
    );
  }
}
