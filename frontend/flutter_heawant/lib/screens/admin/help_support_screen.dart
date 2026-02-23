import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dark theme colors
    final Color _primaryColor = Color(0xFF6366F1);
    final Color _secondaryColor = Color(0xFF8B5CF6);
    final Color _darkBackground = Color(0xFF0F172A);
    final Color _cardBackground = Color(0xFF1E293B);
    final Color _surfaceColor = Color(0xFF334155);
    final Color _textPrimary = Color(0xFFF1F5F9);
    final Color _textSecondary = Color(0xFF94A3B8);
    final Color _successColor = Color(0xFF10B981);
    final Color _warningColor = Color(0xFFF59E0B);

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
          'Bantuan & Dukungan',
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
                      gradient: LinearGradient(
                        colors: [_primaryColor, _secondaryColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        Icons.help_center_rounded,
                        size: 40,
                        color: _textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'Butuh Bantuan?',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Kami siap membantu Anda 24/7',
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

            // FAQ Sections
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _surfaceColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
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
                          color: _primaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _primaryColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.question_answer_rounded,
                            size: 22,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Pertanyaan Umum',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  ..._buildFAQItems(),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Contact Info
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _cardBackground,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _surfaceColor, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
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
                          color: _secondaryColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _secondaryColor.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.contact_support_rounded,
                            size: 22,
                            color: _secondaryColor,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Kontak Kami',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  _buildContactItem(
                    icon: Icons.email_rounded,
                    title: 'Email',
                    value: 'virzarizky151@gmail.com',
                    color: _primaryColor,
                  ),
                  SizedBox(height: 12),
                  _buildContactItem(
                    icon: Icons.phone_rounded,
                    title: 'Telepon',
                    value: '+62 856-7442-814',
                    color: _successColor,
                  ),
                  SizedBox(height: 12),
                  _buildContactItem(
                    icon: Icons.access_time_rounded,
                    title: 'Jam Operasional',
                    value: '24/7 - Setiap Hari',
                    color: _warningColor,
                  ),
                  SizedBox(height: 12),
                  _buildContactItem(
                    icon: Icons.location_on_rounded,
                    title: 'Alamat',
                    value: 'Jl. Smea 6, Jakarta, Indonesia',
                    color: _secondaryColor,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            SizedBox(height: 20),

            // Version info
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _surfaceColor, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: _textSecondary,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Versi Aplikasi: 1.0.0',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFAQItems() {
    final Color _surfaceColor = Color(0xFF334155);
    final Color _textPrimary = Color(0xFFF1F5F9);
    final Color _textSecondary = Color(0xFF94A3B8);
    final Color _primaryColor = Color(0xFF6366F1);

    final faqs = [
      {
        'question': 'Bagaimana cara memesan hewan kurban?',
        'answer':
            '1. Pilih hewan yang diinginkan\n2. Klik "Pesan Sekarang"\n3. Tentukan jumlah pesanan\n4. Konfirmasi pesanan Anda\n5. Lakukan pembayaran sesuai instruksi',
      },
      {
        'question': 'Berapa lama proses pengiriman?',
        'answer':
            'Pengiriman hewan kurban memakan waktu 2-3 hari kerja setelah pembayaran dikonfirmasi. Anda akan menerima notifikasi saat hewan dikirim.',
      },
      {
        'question': 'Bagaimana cara membatalkan pesanan?',
        'answer':
            'Pesanan dapat dibatalkan selama status masih "Menunggu" atau "Pending". Klik tombol "Batalkan Pesanan" di halaman detail order.',
      },
      {
        'question': 'Apa metode pembayaran yang tersedia?',
        'answer':
            'Kami menerima transfer bank, e-wallet (OVO, GoPay, Dana), dan pembayaran via minimarket (Alfamart, Indomaret).',
      },
      {
        'question': 'Bagaimana jika hewan yang diterima tidak sesuai?',
        'answer':
            'Segera hubungi customer service kami dalam waktu 24 jam setelah penerimaan. Kami akan memproses pengembalian atau penggantian.',
      },
    ];

    return faqs.map((faq) {
      return Container(
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: _surfaceColor.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _surfaceColor, width: 1),
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          leading: Icon(
            Icons.help_outline_rounded,
            color: _primaryColor,
          ),
          title: Text(
            faq['question']!,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: _textPrimary,
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                faq['answer']!,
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

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.3), width: 1),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 20,
                color: color,
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}