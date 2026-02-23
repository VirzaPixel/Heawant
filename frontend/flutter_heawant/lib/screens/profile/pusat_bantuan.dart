import 'package:flutter/material.dart';

class PusatBantuanScreen extends StatefulWidget {
  @override
  _PusatBantuanScreenState createState() => _PusatBantuanScreenState();
}

class _PusatBantuanScreenState extends State<PusatBantuanScreen> {
  final List<FAQ> _faqs = [
    FAQ(
      question: 'Bagaimana cara melakukan pembelian?',
      answer: '1. Pilih hewan kurban yang diinginkan\n2. Klik tombol "Beli Sekarang"\n3. Isi data diri dan alamat pengiriman\n4. Pilih metode pembayaran\n5. Konfirmasi pesanan',
    ),
    FAQ(
      question: 'Apa metode pembayaran yang tersedia?',
      answer: 'Kami menerima:\n• Transfer Bank (BCA, BRI, Mandiri, BNI)\n• E-Wallet (OVO, Dana, Gopay, ShopeePay)\n• QRIS\n• COD (Cash On Delivery) untuk area tertentu',
    ),
    FAQ(
      question: 'Berapa lama waktu pengiriman?',
      answer: 'Waktu pengiriman tergantung lokasi:\n• Jabodetabek: 1-2 hari kerja\n• Jawa: 2-3 hari kerja\n• Luar Jawa: 3-5 hari kerja\n• Papua: 5-7 hari kerja',
    ),
    FAQ(
      question: 'Bagaimana jika hewan kurban rusak saat pengiriman?',
      answer: 'Kami menjamin kualitas hewan kurban. Jika ada kerusakan:\n1. Foto kondisi hewan saat diterima\n2. Hubungi customer service\n3. Kami akan proses penggantian atau refund\n4. Proses maksimal 3x24 jam',
    ),
    FAQ(
      question: 'Apakah ada garansi untuk hewan kurban?',
      answer: 'Ya, semua hewan kurban dijamin:\n• Sehat dan bebas penyakit\n• Usia sesuai standar kurban\n• Bobot sesuai yang tertera\n• Sertifikat kesehatan terlampir',
    ),
    FAQ(
      question: 'Bagaimana cara menghubungi customer service?',
      answer: 'Customer service tersedia:\n• WhatsApp: 0856-7442-814\n• Email: virzarizky151@gmail.com\n• Live Chat di aplikasi\n• Telepon: (+62) 856-7442-814\nJam operasional: 08.00 - 20.00 WIB',
    ),
  ];

  final List<Contact> _contacts = [
    Contact(
      type: 'WhatsApp',
      value: '0856-7442-814',
      icon: Icons.chat,
      color: Color(0xFF25D366),
    ),
    Contact(
      type: 'Email',
      value: 'virzarizky151@gmail.com',
      icon: Icons.email,
      color: Color(0xFFEA4335),
    ),
    Contact(
      type: 'Telepon',
      value: '(+62) 856-7442-814',
      icon: Icons.phone,
      color: Color(0xFF4285F4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Pusat Bantuan',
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
            _buildSearchSection(theme, isDarkMode),
            SizedBox(height: 24),
            _buildContactSection(theme, isDarkMode),
            SizedBox(height: 24),
            _buildFAQsSection(theme),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection(ThemeData theme, bool isDarkMode) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.cardColor,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.help_outline,
              size: 60,
              color: theme.colorScheme.primary,
            ),
            SizedBox(height: 16),
            Text(
              'Ada yang bisa kami bantu?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Cari jawaban untuk pertanyaan Anda atau hubungi kami',
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
                fontFamily: 'Poppins',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                style: TextStyle(color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Cari bantuan...',
                  hintStyle: TextStyle(
                    color: theme.hintColor,
                    fontFamily: 'Poppins',
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: theme.colorScheme.primary,
                  ),
                  filled: true,
                  fillColor: isDarkMode ? theme.colorScheme.surface : theme.cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection(ThemeData theme, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hubungi Kami',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            fontFamily: 'Poppins',
          ),
        ),
        SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: theme.cardColor,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: _contacts.map((contact) => _buildContactTile(contact, theme, isDarkMode)).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactTile(Contact contact, ThemeData theme, bool isDarkMode) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _showContactDialog(contact, context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: contact.color.withOpacity(isDarkMode ? 0.15 : 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: contact.color.withOpacity(isDarkMode ? 0.3 : 0.2),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: contact.color.withOpacity(isDarkMode ? 0.2 : 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    contact.icon,
                    color: contact.color,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.type,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        contact.value,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: contact.color,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAQsSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pertanyaan yang Sering Diajukan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
            fontFamily: 'Poppins',
          ),
        ),
        SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: theme.cardColor,
          child: ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _faqs.length,
            separatorBuilder: (context, index) => Divider(
              height: 0,
              color: theme.dividerColor,
            ),
            itemBuilder: (context, index) {
              return _buildFAQItem(_faqs[index], theme);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFAQItem(FAQ faq, ThemeData theme) {
    return ExpansionTile(
      tilePadding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        faq.question,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
          fontFamily: 'Poppins',
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Text(
            faq.answer,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withOpacity(0.8),
              fontFamily: 'Poppins',
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  void _showContactDialog(Contact contact, BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: contact.color.withOpacity(isDarkMode ? 0.15 : 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  contact.icon,
                  size: 40,
                  color: contact.color,
                ),
              ),
              SizedBox(height: 20),
              Text(
                contact.type,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 8),
              Text(
                contact.value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: contact.color,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Tutup',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: theme.dividerColor),
                        foregroundColor: theme.colorScheme.onSurface,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showSuccessSnackbar('Membuka ${contact.type}...', theme);
                      },
                      child: Text(
                        'Hubungi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: contact.color,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessSnackbar(String message, ThemeData theme) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: theme.colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

class Contact {
  final String type;
  final String value;
  final IconData icon;
  final Color color;

  Contact({
    required this.type,
    required this.value,
    required this.icon,
    required this.color,
  });
}

class FAQ {
  final String question;
  final String answer;

  FAQ({
    required this.question,
    required this.answer,
  });
}