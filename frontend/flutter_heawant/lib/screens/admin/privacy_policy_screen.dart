import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dark theme colors (sama dengan tema lain)
    final Color _primaryColor = Color(0xFF6366F1);
    final Color _darkBackground = Color(0xFF0F172A);
    final Color _cardBackground = Color(0xFF1E293B);
    final Color _surfaceColor = Color(0xFF334155);
    final Color _textPrimary = Color(0xFFF1F5F9);
    final Color _textSecondary = Color(0xFF94A3B8);

    return Scaffold(
      backgroundColor: _darkBackground,
      appBar: AppBar(
        backgroundColor: _cardBackground,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _surfaceColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              color: _textPrimary,
              size: 24,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kebijakan Privasi',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: _textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: _cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _surfaceColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _primaryColor.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.privacy_tip_rounded,
                        size: 40,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Kebijakan Privasi HeaWant',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Terakhir diperbarui: 1 Januari 2024',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Content Sections
            ..._buildPrivacySections(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPrivacySections() {
    final Color _cardBackground = Color(0xFF1E293B);
    final Color _surfaceColor = Color(0xFF334155);
    final Color _textPrimary = Color(0xFFF1F5F9);
    final Color _textSecondary = Color(0xFF94A3B8);
    final Color _primaryColor = Color(0xFF6366F1);

    final sections = [
      {
        'title': '1. Pengumpulan Informasi',
        'content':
            'Kami mengumpulkan informasi yang Anda berikan secara langsung saat mendaftar, membuat pesanan, atau menghubungi kami. Informasi tersebut meliputi nama, email, nomor telepon, dan informasi pembayaran.',
      },
      {
        'title': '2. Penggunaan Informasi',
        'content':
            'Informasi yang kami kumpulkan digunakan untuk:\n• Memproses pesanan dan pembayaran\n• Memberikan layanan pelanggan\n• Mengirim notifikasi terkait pesanan\n• Meningkatkan kualitas layanan kami',
      },
      {
        'title': '3. Perlindungan Data',
        'content':
            'Kami menerapkan langkah-langkah keamanan teknis dan organisasi yang sesuai untuk melindungi informasi pribadi Anda dari akses, pengubahan, pengungkapan, atau penghancuran yang tidak sah.',
      },
      {
        'title': '4. Penyimpanan Data',
        'content':
            'Data Anda disimpan dalam server yang aman dan hanya disimpan selama diperlukan untuk tujuan yang ditentukan atau sesuai dengan ketentuan hukum yang berlaku.',
      },
      {
        'title': '5. Hak Pengguna',
        'content':
            'Anda memiliki hak untuk:\n• Mengakses data pribadi Anda\n• Memperbaiki data yang tidak akurat\n• Menghapus data pribadi Anda\n• Membatasi pemrosesan data\n• Menolak pemrosesan data',
      },
      {
        'title': '6. Cookie dan Teknologi Serupa',
        'content':
            'Kami menggunakan cookie untuk meningkatkan pengalaman pengguna. Cookie adalah file teks kecil yang disimpan di perangkat Anda untuk mengingat preferensi dan mengoptimalkan fungsionalitas aplikasi.',
      },
      {
        'title': '7. Pembaruan Kebijakan',
        'content':
            'Kebijakan privasi ini dapat diperbarui dari waktu ke waktu. Perubahan akan diberitahukan melalui aplikasi atau email. Penggunaan aplikasi setelah pembaruan berarti Anda menerima perubahan tersebut.',
      },
      {
        'title': '8. Kontak Kami',
        'content':
            'Jika Anda memiliki pertanyaan tentang kebijakan privasi ini, silakan hubungi kami:\n• Email: virzarizky151@gmail.com\n• Telepon: +62 856-7442-814\n• Alamat: Jl. Smea 6, Jakarta',
      },
    ];

    return sections.map((section) {
      return Container(
        margin: EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: _cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _surfaceColor, width: 1),
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                section['title']!.substring(0, 1),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: _primaryColor,
                ),
              ),
            ),
          ),
          title: Text(
            section['title']!,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: _textPrimary,
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                section['content']!,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  color: _textSecondary,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}