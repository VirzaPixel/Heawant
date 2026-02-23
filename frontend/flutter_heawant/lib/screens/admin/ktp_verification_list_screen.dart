import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';

class KtpVerificationListScreen extends StatefulWidget {
  const KtpVerificationListScreen({Key? key}) : super(key: key);

  @override
  _KtpVerificationListScreenState createState() =>
      _KtpVerificationListScreenState();
}

class _KtpVerificationListScreenState extends State<KtpVerificationListScreen> {
  bool _isLoading = false;
  List<dynamic> _allVerifications = [];

  // Theme Colors - Matching Admin Dashboard Dark Theme
  static const Color scaffoldBg = Color(0xFF121212);
  static const Color cardBg = Color(0xFF1E1E1E);
  static const Color accentColor = Color(0xFF80CBC4);
  static const Color textMain = Colors.white;
  static const Color textSecondary = Colors.white70;

  @override
  void initState() {
    super.initState();
    _loadVerifications();
  }

  Future<void> _loadVerifications({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final result = await authProvider.getAllKTPVerifications();

      if (mounted) {
        setState(() {
          _allVerifications = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showSnackBar('Gagal memuat data: $e', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _getImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http')) return path;

    String baseUrl = AppConstants.baseUrl;
    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }

    String cleanPath = path;
    while (cleanPath.startsWith('/')) {
      cleanPath = cleanPath.substring(1);
    }

    return '$baseUrl/$cleanPath';
  }

  Future<void> _approveVerification(int userId, String userName) async {
    final confirmed = await _showActionDialog(
      'Setujui Verifikasi',
      'Apakah Anda yakin ingin menyetujui verifikasi KTP untuk $userName?',
      'Setujui',
      Colors.greenAccent[700]!,
    );

    if (confirmed != true) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.approveKTPVerification(userId);

      if (mounted) {
        _showSnackBar('Verifikasi berhasil disetujui', Colors.green);
        _loadVerifications(showLoader: false);
      }
    } catch (e) {
      if (mounted) _showSnackBar('Gagal menyetujui: $e', Colors.red);
    }
  }

  Future<void> _rejectVerification(int userId, String userName) async {
    final TextEditingController reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tolak Verifikasi',
            style: TextStyle(color: textMain, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Berikan alasan penolakan untuk $userName:',
                style: const TextStyle(color: textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              style: const TextStyle(color: textMain),
              decoration: InputDecoration(
                hintText: 'Alasan Penolakan (Contoh: Foto Buram)',
                hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
                filled: true,
                fillColor: Colors.black26,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide:
                        const BorderSide(color: Colors.redAccent, width: 1)),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tolak',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.rejectKTPVerification(userId, reasonController.text);

      if (mounted) {
        _showSnackBar('Verifikasi ditolak', Colors.orange);
        _loadVerifications(showLoader: false);
      }
    } catch (e) {
      if (mounted) _showSnackBar('Gagal menolak: $e', Colors.red);
    }
  }

  Future<bool?> _showActionDialog(
      String title, String content, String btnText, Color btnColor) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style:
                const TextStyle(color: textMain, fontWeight: FontWeight.bold)),
        content: Text(content, style: const TextStyle(color: textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: btnColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(btnText,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: scaffoldBg,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: textMain, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Verifikasi KTP',
              style: TextStyle(
                  color: textMain, fontWeight: FontWeight.bold, fontSize: 18)),
          actions: [
            IconButton(
              onPressed: () => _loadVerifications(),
              icon: const Icon(Icons.refresh_rounded, color: accentColor),
            )
          ],
          bottom: const TabBar(
            indicatorColor: accentColor,
            labelColor: accentColor,
            unselectedLabelColor: textSecondary,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Diterima'),
              Tab(text: 'Ditolak'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildListByStatus('pending'),
            _buildListByStatus('approved'),
            _buildListByStatus('rejected'),
          ],
        ),
      ),
    );
  }

  Widget _buildListByStatus(String status) {
    final filtered = _allVerifications.where((v) {
      final vStatus = v['verification_status'] ?? 'pending';
      return vStatus == status;
    }).toList();

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: accentColor));
    }

    if (filtered.isEmpty) {
      return _buildEmptyState(status);
    }

    return RefreshIndicator(
      onRefresh: () => _loadVerifications(showLoader: false),
      color: accentColor,
      backgroundColor: cardBg,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          return _buildVerificationCard(filtered[index]);
        },
      ),
    );
  }

  Widget _buildEmptyState(String status) {
    String message = 'Tidak ada data';
    IconData icon = Icons.check_circle_rounded;
    Color iconColor = Colors.greenAccent;

    if (status == 'pending') {
      message = 'Semua permintaan sudah diproses';
    } else if (status == 'approved') {
      message = 'Belum ada user yang disetujui';
      icon = Icons.verified_user_rounded;
      iconColor = accentColor;
    } else if (status == 'rejected') {
      message = 'Belum ada user yang ditolak';
      icon = Icons.error_outline_rounded;
      iconColor = Colors.redAccent;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: const BoxDecoration(
              color: cardBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 70, color: iconColor),
          ),
          const SizedBox(height: 24),
          Text(message,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: textSecondary)),
        ],
      ),
    );
  }

  Widget _buildVerificationCard(dynamic user) {
    final name = user['name'] ?? 'Guest User';
    final email = user['email'] ?? 'No Email';
    final ktpUrl = user['ktp_url'] ?? '';
    final status = user['verification_status'] ?? 'pending';

    final userId = user['id'] ?? user['ID'];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: accentColor.withOpacity(0.2),
                  child: Text(name[0].toUpperCase(),
                      style: const TextStyle(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: textMain)),
                      Text(email,
                          style: const TextStyle(
                              fontSize: 13, color: textSecondary)),
                    ],
                  ),
                ),
                if (status != 'pending')
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: status == 'approved'
                          ? Colors.green.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status == 'approved' ? 'Diterima' : 'Ditolak',
                      style: TextStyle(
                        color: status == 'approved'
                            ? Colors.green[300]
                            : Colors.red[300],
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (ktpUrl.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: GestureDetector(
                  onTap: () => _showFullImage(ktpUrl),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CachedNetworkImage(
                        imageUrl: _getImageUrl(ktpUrl),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                            color: Colors.black26,
                            height: 200,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: accentColor))),
                        errorWidget: (context, url, error) => Container(
                          height: 200,
                          width: double.infinity,
                          color: Colors.black38,
                          child: const Center(
                            child: Icon(Icons.broken_image_rounded,
                                size: 40, color: Colors.white24),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.black.withOpacity(0.5),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.fullscreen_rounded,
                                  color: Colors.white, size: 20),
                              SizedBox(width: 6),
                              Text('Ketuk untuk Perbesar',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (status == 'pending')
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (userId != null) _rejectVerification(userId, name);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(
                            color: Colors.redAccent, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Tolak',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (userId != null) _approveVerification(userId, name);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      child: const Text('Setujui',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showFullImage(String path) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: _getImageUrl(path),
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(color: accentColor)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
