import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  // API Base URL - GANTI DENGAN IP KOMPUTER ANDA 
  static String baseUrl = dotenv.env['BASE_URL'] ?? '';

  // App Info
  static const String appName = 'HeaWant';
  static const String appTagline = 'Jual Beli Hewan Kurban';

  // Colors
  static const int primaryColor = 0xFFD32F2F; // Merah Islami
  static const int secondaryColor = 0xFF388E3C;
  static const int accentColor = 0xFFFF9800; // Orange
  static const int backgroundColor = 0xFFF5F5F5;
  static const int textColor = 0xFF333333;
  static const int textLightColor = 0xFF666666;

  // Assets
  static const String placeholderImage =
      'https://via.placeholder.com/400x300?text=Hewan+Kurban';
}
