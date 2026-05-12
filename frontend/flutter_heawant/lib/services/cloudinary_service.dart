import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../core/config/cloudinary_config.dart';

class CloudinaryService {
  // Ambil dari .env via CloudinaryConfig (dengan fallback)
  static String get _cloudName => CloudinaryConfig.cloudName;
  static String get _uploadPreset => CloudinaryConfig.uploadPreset;
  
  static String get _uploadUrl => 'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';
  
  // Max file size: 5MB
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5MB in bytes
  
  /// Validasi ukuran file sebelum upload
  static bool validateFileSize(Uint8List? bytes, String? filePath) {
    if (bytes == null) return true; // No file to validate
    
    if (bytes.length > maxFileSizeBytes) {
      return false;
    }
    return true;
  }
  
  /// Get error message for file size
  static String getFileSizeError(Uint8List bytes) {
    final sizeMB = bytes.length / (1024 * 1024);
    return 'Ukuran file terlalu besar (${sizeMB.toStringAsFixed(2)} MB). Maksimum 5MB.';
  }
  
  /// Upload image to Cloudinary
  static Future<String?> uploadImage(
    Uint8List imageBytes, {
    String? folder = 'heawant_chat_file',
    String? fileName,
  }) async {
    try {
      // Cek env sudah ke-load
      if (_cloudName.isEmpty || _uploadPreset.isEmpty) {
        throw Exception(
          'Cloudinary config missing. Pastikan file assets/.env sudah ada dengan:\n'
          'CLOUDINARY_CLOUD_NAME=dkkyvggnz\n'
          'CLOUDINARY_UPLOAD_PRESET=heawant'
        );
      }
      
      // Validasi ukuran
      if (!validateFileSize(imageBytes, null)) {
        throw Exception(getFileSizeError(imageBytes));
      }
      
      print('📤 Uploading to Cloudinary...');
      print('   URL: $_uploadUrl');
      print('   Cloud Name: $_cloudName');
      print('   Upload Preset: $_uploadPreset');
      print('   Folder: $folder');
      
      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
      
      // Add fields
      request.fields['upload_preset'] = _uploadPreset;
      if (folder != null) {
        request.fields['folder'] = folder;
      }
      
      // Add file
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final name = fileName ?? 'chat_$timestamp.jpg';
      
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: name,
        ),
      );
      
      // Send request
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(responseData);
        final imageUrl = jsonData['secure_url'] as String?;
        print('✅ Cloudinary upload success: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Cloudinary upload failed: ${response.statusCode}');
        print('Response: $responseData');
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error uploading to Cloudinary: $e');
      rethrow;
    }
  }
  
  /// Delete image from Cloudinary (optional)
  static Future<bool> deleteImage(String publicId) async {
    // Note: Deleting requires API key/secret - untuk sekarang skip
    // Bisa diimplementasikan dengan backend function
    print('⚠️ Delete image not implemented yet. Public ID: $publicId');
    return false;
  }
  
  /// Get public ID from URL (untuk delete nanti)
  static String? getPublicIdFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      if (segments.length >= 2) {
        // Format: /image/upload/v1234567890/folder/public_id.jpg
        final uploadIndex = segments.indexOf('upload');
        if (uploadIndex != -1 && segments.length > uploadIndex + 2) {
          final publicIdWithExtension = segments.sublist(uploadIndex + 2).join('/');
          return publicIdWithExtension.replaceAll(RegExp(r'\.[^.]+$'), '');
        }
      }
      return null;
    } catch (e) {
      print('❌ Error parsing URL: $e');
      return null;
    }
  }
}
