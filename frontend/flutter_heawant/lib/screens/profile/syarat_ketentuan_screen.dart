import 'package:flutter/material.dart';

class SyaratKetentuanScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Syarat & Ketentuan',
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
            ..._buildTermsSections(theme, isDarkMode),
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
              Icons.description_outlined,
              size: 60,
              color: theme.colorScheme.primary,
            ),
            SizedBox(height: 16),
            Text(
              'Syarat & Ketentuan Penggunaan',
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
              'Dengan menggunakan aplikasi ini, Anda menyetujui syarat dan ketentuan berikut',
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontFamily: 'Poppins',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(isDarkMode ? 0.15 : 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(isDarkMode ? 0.3 : 0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_outlined, 
                    color: Colors.amber[isDarkMode ? 400 : 700], 
                    size: 20
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Harap baca dengan seksama sebelum menggunakan layanan kami.',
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

  List<Widget> _buildTermsSections(ThemeData theme, bool isDarkMode) {
    final sections = [
      TermsSection(
        title: '1. Penerimaan Syarat',
        content: 'Dengan mengakses dan menggunakan aplikasi HeaWant, Anda setuju untuk terikat dengan syarat dan ketentuan ini. Jika tidak setuju, harap tidak menggunakan aplikasi.',
        icon: Icons.check_circle_outline,
      ),
      TermsSection(
        title: '2. Pendaftaran Akun',
        content: 'Untuk menggunakan fitur lengkap:\n• Berusia minimal 17 tahun\n• Menyediakan informasi yang akurat\n• Menjaga kerahasiaan akun\n• Bertanggung jawab atas aktivitas akun',
        icon: Icons.person_add_outlined,
      ),
      TermsSection(
        title: '3. Pembelian dan Pembayaran',
        content: 'Ketentuan pembelian:\n• Harga dapat berubah sewaktu-waktu\n• Pembayaran harus lengkap sebelum pengiriman\n• Metode pembayaran yang tersedia dapat berubah\n• Pajak dan biaya tambahan sesuai ketentuan',
        icon: Icons.payment_outlined,
      ),
      TermsSection(
        title: '4. Pengiriman',
        content: 'Kebijakan pengiriman:\n• Waktu pengiriman estimasi\n• Resiko kerusakan selama pengiriman ditanggung kami\n• Penerima harus memeriksa kondisi barang\n• Biaya pengiriman sesuai lokasi',
        icon: Icons.local_shipping_outlined,
      ),
      TermsSection(
        title: '5. Pengembalian dan Refund',
        content: 'Kebijakan pengembalian:\n• Pengembalian dalam 24 jam setelah penerimaan\n• Barang harus dalam kondisi original\n• Biaya pengembalian ditanggung pembeli\n• Refund diproses dalam 3-7 hari kerja',
        icon: Icons.assignment_return_outlined,
      ),
      TermsSection(
        title: '6. Larangan Penggunaan',
        content: 'Pengguna dilarang:\n• Melanggar hak kekayaan intelektual\n• Menyebarkan konten ilegal\n• Mengganggu sistem aplikasi\n• Melakukan penipuan atau pemalsuan\n• Menggunakan untuk tujuan ilegal',
        icon: Icons.block_outlined,
      ),
      TermsSection(
        title: '7. Pembatasan Tanggung Jawab',
        content: 'HeaWant tidak bertanggung jawab atas:\n• Gangguan teknis di luar kendali\n• Kesalahan informasi dari pihak ketiga\n• Kerugian tidak langsung\n• Force majeure',
        icon: Icons.warning_outlined,
      ),
      TermsSection(
        title: '8. Perubahan Syarat',
        content: 'Kami berhak mengubah syarat dan ketentuan. Perubahan akan diberitahukan dan berlaku efektif setelah dipublikasikan.',
        icon: Icons.edit_outlined,
      ),
      TermsSection(
        title: '9. Hukum yang Berlaku',
        content: 'Syarat dan ketentuan ini diatur oleh hukum Republik Indonesia. Sengketa akan diselesaikan di pengadilan yang berwenang di Jakarta.',
        icon: Icons.gavel_outlined,
      ),
      TermsSection(
        title: '10. Kontak',
        content: 'Untuk pertanyaan tentang syarat dan ketentuan:\n• Email: virzarizky151@gmail.com\n• Telepon: (+62) 856-7442-814\n• Jam operasional: Senin-Jumat, 09.00-17.00 WIB',
        icon: Icons.contact_page_outlined,
      ),
    ];

    return sections.map((section) => _buildTermsSectionCard(section, theme, isDarkMode)).toList();
  }

  Widget _buildTermsSectionCard(TermsSection section, ThemeData theme, bool isDarkMode) {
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

class TermsSection {
  final String title;
  final String content;
  final IconData icon;

  TermsSection({
    required this.title,
    required this.content,
    required this.icon,
  });
}