import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryConfig {
  // Prioritas 1: Dari .env
  static String get cloudName => 
    dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? 
    // Fallback: hardcoded (buat sementara debug)
    'dkkyvggnz';
    
  static String get uploadPreset => 
    dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? 
    // Fallback: hardcoded (buat sementara debug)
    'heawant';

  static bool get isConfigured => 
    cloudName.isNotEmpty && 
    uploadPreset.isNotEmpty &&
    cloudName != 'YOUR_CLOUD_NAME';

  static void debugPrint() {
    print('🔧 Cloudinary Config:');
    print('   CLOUDINARY_CLOUD_NAME from env: ${dotenv.env['CLOUDINARY_CLOUD_NAME']}');
    print('   CLOUDINARY_UPLOAD_PRESET from env: ${dotenv.env['CLOUDINARY_UPLOAD_PRESET']}');
    print('   Final cloudName: $cloudName');
    print('   Final uploadPreset: $uploadPreset');
    print('   isConfigured: $isConfigured');
  }
}
