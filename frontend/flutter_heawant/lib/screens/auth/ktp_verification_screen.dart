import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';

class KtpVerificationScreen extends StatefulWidget {
  final Map<String, dynamic>? registrationData;
  const KtpVerificationScreen({Key? key, this.registrationData})
      : super(key: key);

  @override
  _KtpVerificationScreenState createState() => _KtpVerificationScreenState();
}

class _KtpVerificationScreenState extends State<KtpVerificationScreen>
    with SingleTickerProviderStateMixin {
  XFile? _imageFile;
  Uint8List? _imageBytes;
  final _picker = ImagePicker();
  bool _isProcessing = false;
  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _scanAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(_animationController);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageFile = pickedFile;
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _verify() async {
    if (_imageFile == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final response;

      if (widget.registrationData != null) {
        // Mode Pendaftaran Baru: Kirim data user + KTP sekaligus
        await authProvider.registerWithKTP(
          name: widget.registrationData!['name'],
          email: widget.registrationData!['email'],
          password: widget.registrationData!['password'],
          imageBytes: _imageBytes!,
          fileName: _imageFile!.name,
        );

        if (authProvider.error != null) throw Exception(authProvider.error);

        // Berhasil daftar + verifikasi, arahkan ke login
        if (mounted) {
          _showSuccessDialog('Registrasi & Verifikasi Berhasil!',
              'Akun Anda telah dibuat dan diaktifkan otomatis.');
        }
        return;
      } else {
        // Mode Verifikasi Saja (untuk user yang sudah ada tapi unverified)
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getInt('temp_user_id');

        if (userId == null) {
          throw Exception('User ID tidak ditemukan. Silakan login ulang.');
        }

        response = await authProvider.verifyKTP(
            userId, _imageBytes!, _imageFile!.name);
      }

      if (authProvider.error == null) {
        String nik = response['nik'] ?? 'Tidak terdeteksi';
        if (mounted) {
          _showSuccessDialog('Verifikasi Berhasil',
              'Data KTP Anda telah berhasil diekstrak otomatis:',
              nik: nik);
        }
      } else {
        throw Exception(authProvider.error);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      setState(() {
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary.withOpacity(0.8),
              theme.colorScheme.primary,
              Colors.black87,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Verifikasi KTP',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan unggah foto KTP asli Anda untuk mengaktifkan akun.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 40),

                // Card Preview
                Container(
                  width: double.infinity,
                  height: 220,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Stack(
                      children: [
                        if (_imageBytes != null)
                          Image.memory(
                            _imageBytes!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          )
                        else
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.credit_card,
                                    size: 60, color: Colors.white54),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada foto terpilih',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ],
                            ),
                          ),

                        // Scanning Animation Overlay
                        if (_isProcessing)
                          AnimatedBuilder(
                            animation: _scanAnimation,
                            builder: (context, child) {
                              return Positioned(
                                top: _scanAnimation.value * 220 - 2,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.greenAccent,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.greenAccent.withOpacity(0.8),
                                        blurRadius: 10,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                        if (_isProcessing)
                          Container(
                            color: Colors.black26,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const CircularProgressIndicator(
                                      color: Colors.white),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Sedang Men-scan KTP...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                            blurRadius: 10, color: Colors.black)
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Instructions
                _buildInstructionRow(Icons.check_circle_outline,
                    'Pastikan KTP asli (Bukan fotokopi)'),
                _buildInstructionRow(Icons.check_circle_outline,
                    'Identitas harus terlihat jelas & terang'),
                _buildInstructionRow(
                    Icons.check_circle_outline, 'Foto tidak terpotong (Utuh)'),

                const SizedBox(height: 50),

                // Buttons
                if (!_isProcessing) ...[
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: Icon(Icons.camera_alt),
                    label: Text(_imageBytes == null
                        ? 'Ambil / Pilih Foto KTP'
                        : 'Ganti Foto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: theme.colorScheme.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_imageFile != null)
                    ElevatedButton(
                      onPressed: _verify,
                      child: const Text('Verifikasi Sekarang'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent[700],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                ],

                const SizedBox(height: 20),
                if (!_isProcessing)
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).pushReplacementNamed('/login'),
                    child: const Text(
                      'Batal dan Kembali ke Login',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.greenAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String message, {String? nik}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (nik != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('NIK:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(nik,
                        style: const TextStyle(
                            letterSpacing: 1.2, color: Colors.blue)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
                'Data Anda telah dikirim dan menunggu verifikasi admin. Kami akan memberitahu Anda lewat email jika sudah aktif.'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              // Redirect ke halaman login setelah berhasil daftar/upload KTP
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (route) => false);
            },
            child: const Text('Ke Halaman Login'),
          ),
        ],
      ),
    );
  }
}
