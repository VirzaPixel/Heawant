import 'package:flutter/material.dart';

class KebijakanPrivasiScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Kebijakan Privasi',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            fontFamily: 'Poppins',
            color: theme.appBarTheme.foregroundColor,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        elevation: 3,
        centerTitle: false,
        iconTheme: IconThemeData(color: theme.appBarTheme.foregroundColor),
        shape: Border(
          bottom: BorderSide(
            color: theme.dividerColor,
            width: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(theme, isDarkMode),
            SizedBox(height: 24),
            ..._buildPrivacySections(theme, isDarkMode),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(ThemeData theme, bool isDarkMode) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.privacy_tip_outlined,
              size: 60,
              color: theme.colorScheme.primary,
            ),
            SizedBox(height: 16),
            Text(
              'Kebijakan Privasi HeaWant',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
                fontFamily: 'Poppins',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Terakhir diperbarui: 1 Desember 2024',
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(isDarkMode ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline, 
                    color: theme.colorScheme.primary, 
                    size: 20
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Dokumen ini menjelaskan bagaimana kami mengumpulkan, menggunakan, dan melindungi data Anda.',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurface.withOpacity(0.8),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPrivacySections(ThemeData theme, bool isDarkMode) {
    final sections = [
      PrivacySection(
        title: '1. Informasi yang Kami Kumpulkan',
        content: 'Kami mengumpulkan informasi berikut untuk memberikan layanan terbaik:\n• Data pribadi (nama, email, nomor telepon)\n• Data transaksi (riwayat pembelian, pembayaran)\n• Data perangkat (IP address, jenis perangkat)\n• Data lokasi (untuk pengiriman)',
        icon: Icons.collections_bookmark_outlined,
      ),
      PrivacySection(
        title: '2. Penggunaan Informasi',
        content: 'Informasi yang kami kumpulkan digunakan untuk:\n• Memproses pesanan dan pembayaran\n• Mengirimkan notifikasi penting\n• Meningkatkan pengalaman pengguna\n• Mencegah penipuan dan penyalahgunaan\n• Menganalisis tren penggunaan',
        icon: Icons.settings_applications_outlined,
      ),
      PrivacySection(
        title: '3. Perlindungan Data',
        content: 'Kami melindungi data Anda dengan:\n• Enkripsi data selama transfer\n• Penyimpanan server yang aman\n• Akses terbatas untuk karyawan\n• Audit keamanan berkala\n• Sistem backup yang terjamin',
        icon: Icons.security_outlined,
      ),
      PrivacySection(
        title: '4. Berbagi Informasi',
        content: 'Kami TIDAK menjual data Anda. Informasi mungkin dibagikan dengan:\n• Mitra pengiriman (untuk pengiriman)\n• Penyedia pembayaran (untuk transaksi)\n• Pihak berwenang (jika diwajibkan hukum)\n• Dengan persetujuan Anda',
        icon: Icons.share_outlined,
      ),
      PrivacySection(
        title: '5. Hak Pengguna',
        content: 'Anda memiliki hak untuk:\n• Mengakses data pribadi Anda\n• Memperbaiki data yang tidak akurat\n• Menghapus data pribadi\n• Menolak pemrosesan data\n• Mendownload data Anda',
        icon: Icons.gpp_good_outlined,
      ),
      PrivacySection(
        title: '6. Cookie dan Teknologi Serupa',
        content: 'Kami menggunakan cookie untuk:\n• Mengingat preferensi Anda\n• Menganalisis penggunaan aplikasi\n• Menampilkan konten yang relevan\n• Mengoptimalkan performa',
        icon: Icons.cookie_outlined,
      ),
      PrivacySection(
        title: '7. Perubahan Kebijakan',
        content: 'Kami dapat memperbarui kebijakan privasi ini. Perubahan akan diberitahukan melalui:\n• Notifikasi di aplikasi\n• Email kepada pengguna\n• Pembaruan di halaman ini',
        icon: Icons.update_outlined,
      ),
      PrivacySection(
        title: '8. Hubungi Kami',
        content: 'Untuk pertanyaan tentang kebijakan privasi:\n• Email: virzarizky151@gmail.com\n• Telepon: (+62) 856-7442-814\n• Alamat: Jl. Smea 6, Jakarta',
        icon: Icons.contact_support_outlined,
      ),
    ];

    return sections.map((section) => _buildPrivacySectionCard(section, theme, isDarkMode)).toList();
  }

  Widget _buildPrivacySectionCard(PrivacySection section, ThemeData theme, bool isDarkMode) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(isDarkMode ? 0.2 : 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                section.icon,
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    section.content,
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                      fontFamily: 'Poppins',
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacySection {
  final String title;
  final String content;
  final IconData icon;

  PrivacySection({
    required this.title,
    required this.content,
    required this.icon,
  });
}