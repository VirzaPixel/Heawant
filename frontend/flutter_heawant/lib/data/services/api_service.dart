import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/animal_model.dart';
import '../models/order_model.dart';
import '../models/chat_model.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';

class ApiService {
  String get baseUrl => AppConstants.baseUrl;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // ============ AUTH ============
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('🌐 [API] POST $baseUrl/login');

      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 10));

      print('📥 [API] Response status: ${response.statusCode}');
      print('📥 [API] Response body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else if (response.statusCode == 403) {
        // Unverified account
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Login gagal');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyKTP(
    int userId,
    Uint8List imageBytes,
    String fileName,
  ) async {
    try {
      print('🌐 [API] POST $baseUrl/verify-ktp/$userId (Web Compatible)');

      final url = Uri.parse('$baseUrl/verify-ktp/$userId');
      var request = http.MultipartRequest('POST', url);

      request.files.add(
        http.MultipartFile.fromBytes(
          'ktp',
          imageBytes,
          filename: fileName,
        ),
      );

      final streamResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamResponse);

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Verifikasi KTP gagal');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> registerWithKTP({
    required String name,
    required String email,
    required String password,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      print('🌐 [API] POST $baseUrl/register-with-ktp');

      final url = Uri.parse('$baseUrl/register-with-ktp');
      var request = http.MultipartRequest('POST', url);

      request.fields['name'] = name;
      request.fields['email'] = email;
      request.fields['password'] = password;

      request.files.add(
        http.MultipartFile.fromBytes(
          'ktp',
          imageBytes,
          filename: fileName,
        ),
      );

      final streamResponse =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamResponse);

      print('📥 [API] Register response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        String errorMessage = 'Terjadi kesalahan (${response.statusCode})';
        try {
          final errorData = json.decode(response.body);
          errorMessage = errorData['error'] ?? 'Registrasi & Verifikasi gagal';
        } catch (_) {
          // If not JSON (like a 404 HTML page)
          if (response.statusCode == 404) {
            errorMessage =
                'Endpoint tidak ditemukan (404). Pastikan backend sudah diupdate.';
          }
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ [API] Register error: $e');
      rethrow;
    }
  }

  Future<void> register(String name, String email, String password) async {
    try {
      print('🌐 [API] POST $baseUrl/register');

      final response = await http
          .post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
        }),
      )
          .timeout(
        Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );

      print('📥 [API] Register response: ${response.statusCode}');

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['error'] ?? 'Registrasi gagal';
        throw Exception(errorMessage);
      }

      print('✅ [API] Registration successful');
    } catch (e) {
      print('❌ [API] Register error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  // ============ ANIMALS ============
  Future<List<AnimalModel>> getAnimals() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.animals),
        headers: await _getHeaders(includeAuth: false),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => AnimalModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load animals: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load animals: $e');
    }
  }

  Future<AnimalModel> getAnimal(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.animals}/$id'),
        headers: await _getHeaders(includeAuth: false),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AnimalModel.fromJson(data);
      } else if (response.statusCode == 404) {
        throw Exception('Animal not found');
      } else {
        throw Exception('Failed to load animal detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load animal detail: $e');
    }
  }

  // ============ ORDERS ============
  Future<Map<String, dynamic>> createOrder({
    required int animalId,
    required int quantity,
  }) async {
    try {
      final headers = await _getHeaders();

      final response = await http.post(
        Uri.parse(ApiConstants.orders),
        headers: headers,
        body: json.encode({
          'animal_id': animalId,
          'quantity': quantity,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(
            error['error'] ?? 'Failed to create order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  Future<List<OrderModel>> getMyOrders() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(ApiConstants.myOrders),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data.map((json) {
          try {
            return OrderModel.fromJson(json);
          } catch (e) {
            return OrderModel(
              id: json['id'] ?? 0,
              userId: json['user_id'] ?? 0,
              status: OrderStatus.pending,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
              orderItems: [],
              totalAmount: 0.0,
            );
          }
        }).toList();
      } else {
        throw Exception('Failed to get orders: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get orders: $e');
    }
  }

  Future<OrderModel> getOrderDetail(int orderId, {bool isAdmin = false}) async {
    try {
      final headers = await _getHeaders();

      String endpoint;
      if (isAdmin) {
        endpoint = ApiConstants.adminOrderDetail(orderId);
      } else {
        endpoint = '${AppConstants.baseUrl}/orders/$orderId';
      }

      final response = await http.get(
        Uri.parse(endpoint),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['data'] != null) {
          return OrderModel.fromJson(data['data']);
        } else {
          return OrderModel.fromJson(data);
        }
      } else if (response.statusCode == 404) {
        throw Exception('Order not found');
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ??
            error['error'] ??
            'Failed to load order details: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load order details: $e');
    }
  }

  // ============ PROFILE ============
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await _getHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/profile'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is! Map<String, dynamic>) {
          throw Exception('Invalid profile response format');
        }

        final result = Map<String, dynamic>.from(data);

        if (result['name'] == null || result['name'].toString().isEmpty) {
          if (result['email'] != null) {
            final email = result['email'].toString();
            result['name'] = email.split('@')[0];
          } else {
            result['name'] = 'User';
          }
        }

        return result;
      } else if (response.statusCode == 401) {
        throw Exception('UNAUTHORIZED');
      } else {
        throw Exception('Failed to get profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }

  Future<Map<String, dynamic>> updateProfile(String name, String email) async {
    try {
      final headers = await _getHeaders();

      final response = await http.put(
        Uri.parse('$baseUrl/profile'),
        headers: headers,
        body: json.encode({
          'name': name,
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<Map<String, dynamic>> cancelOrder(int orderId) async {
    try {
      final headers = await _getHeaders();

      final response = await http.put(
        Uri.parse('$baseUrl/orders/cancel/$orderId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Gagal membatalkan order: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Gagal membatalkan order: $e');
    }
  }

  // ============ ADMIN METHODS ============
  Future<List<OrderModel>> getAdminOrders() async {
    final headers = await _getHeaders();

    final response = await http.get(
      Uri.parse(ApiConstants.adminOrders),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> ordersJson = data['data'] ?? [];
      return ordersJson.map((json) => OrderModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load admin orders: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> acceptOrder(int orderId) async {
    final headers = await _getHeaders();

    final response = await http.patch(
      Uri.parse(ApiConstants.acceptOrder(orderId)),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(
          error['message'] ?? 'Failed to accept order: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> rejectOrder(int orderId) async {
    final headers = await _getHeaders();

    final response = await http.patch(
      Uri.parse(ApiConstants.rejectOrder(orderId)),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(
          error['message'] ?? 'Failed to reject order: ${response.statusCode}');
    }
  }

  Future<AnimalModel> createAnimal(AnimalModel animal) async {
    final headers = await _getHeaders();

    final response = await http.post(
      Uri.parse(ApiConstants.adminAnimals),
      headers: headers,
      body: json.encode(animal.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      return AnimalModel.fromJson(data);
    } else {
      throw Exception('Failed to create animal: ${response.statusCode}');
    }
  }

  Future<AnimalModel> updateAnimal(int id, AnimalModel animal) async {
    final headers = await _getHeaders();

    final response = await http.put(
      Uri.parse(ApiConstants.adminAnimalDetail(id)),
      headers: headers,
      body: json.encode(animal.toJson()),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return AnimalModel.fromJson(data);
    } else {
      throw Exception('Failed to update animal: ${response.statusCode}');
    }
  }

  Future<void> deleteAnimal(int id) async {
    final headers = await _getHeaders();

    final response = await http.delete(
      Uri.parse(ApiConstants.adminAnimalDetail(id)),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete animal: ${response.statusCode}');
    }
  }

  // User send message → POST /chat
  Future<void> sendUserMessage({
    required String message,
    int? orderId,
    String? imagePath,
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/chat');

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['message'] = message;
    if (orderId != null) {
      request.fields['order_id'] = orderId.toString();
    }

    if (imageBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName,
        ),
      );
    } else if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    }

    final response = await request.send();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send message: ${response.statusCode}');
    }
  }

  // User get chats → GET /chat/order/:order_id
  Future<List<ChatMessage>> getUserChats({
    required int? orderId,
    required int currentUserId,
  }) async {
    final headers = await _getHeaders();
    final orderIdParam = orderId ?? 0;
    final url = Uri.parse('$baseUrl/chat/order/$orderIdParam');

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);

      List<dynamic> messagesList = [];

      if (data is Map<String, dynamic>) {
        if (data.containsKey('data') && data['data'] is List) {
          messagesList = data['data'];
        }
      } else if (data is List) {
        messagesList = data;
      }

      return messagesList.map((item) {
        return ChatMessage.fromJson(item, currentUserId);
      }).toList();
    } else {
      throw Exception('Failed to load chats: ${response.statusCode}');
    }
  }

  // Admin get user list → GET /admin/chats
  Future<List<ChatUser>> getChatUsers() async {
    final headers = await _getHeaders();
    final url = Uri.parse('$baseUrl/admin/chats');

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['success'] == true && data['data'] is List) {
        final List<dynamic> usersData = data['data'];
        return usersData.map((item) => ChatUser.fromJson(item)).toList();
      } else {
        throw Exception('Invalid response format');
      }
    } else if (response.statusCode == 401) {
      throw Exception('UNAUTHORIZED');
    } else {
      throw Exception('Failed to load chat users: ${response.statusCode}');
    }
  }

  // Admin get user chats → GET /admin/chats/user/:userId
  Future<List<ChatMessage>> getAdminUserChats({
    required int userId,
    int? orderId,
    required int currentAdminId,
  }) async {
    final headers = await _getHeaders();

    final url = Uri.parse('$baseUrl/admin/chats/user/$userId');
    final Map<String, String> queryParams = {};
    if (orderId != null) {
      queryParams['order_id'] = orderId.toString();
    }
    final finalUrl =
        Uri.parse(url.toString()).replace(queryParameters: queryParams);

    final response = await http.get(finalUrl, headers: headers);

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);

      List<dynamic> messagesList = [];

      if (data is Map<String, dynamic>) {
        if (data.containsKey('data') && data['data'] is List) {
          messagesList = data['data'];
        } else if (data.containsKey('chats') && data['chats'] is List) {
          messagesList = data['chats'];
        }
      } else if (data is List) {
        messagesList = data;
      }

      return messagesList.map((item) {
        return ChatMessage.fromJson(item, currentAdminId);
      }).toList();
    } else {
      throw Exception('Failed to load user chats: ${response.statusCode}');
    }
  }

  // Admin reply → POST /admin/chats/reply
  Future<void> sendAdminReply({
    required int userId,
    required String message,
    int? orderId,
    String? imagePath,
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    final token = await _getToken();
    final url = Uri.parse('$baseUrl/admin/chats/reply');

    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';

    request.fields['user_id'] = userId.toString();
    request.fields['message'] = message;
    if (orderId != null) {
      request.fields['order_id'] = orderId.toString();
    }

    // Support both web (imageBytes) and mobile (imagePath)
    if (imageBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: fileName,
        ),
      );
    } else if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));
    }

    final response = await request.send();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to send reply: ${response.statusCode}');
    }
  }

  // ============ KTP VERIFICATION ============

  Future<Map<String, dynamic>> submitKTP(
    Uint8List imageBytes,
    String fileName,
  ) async {
    try {
      final token = await _getToken();
      print('🌐 [API] POST $baseUrl/ktp/submit');

      final url = Uri.parse('$baseUrl/ktp/submit');
      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';

      request.files.add(
        http.MultipartFile.fromBytes(
          'ktp',
          imageBytes,
          filename: fileName,
        ),
      );

      final streamResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamResponse);

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Submit KTP gagal');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getAllKTPVerifications() async {
    try {
      final headers = await _getHeaders();
      print('🌐 [API] GET $baseUrl/admin/ktp/all');

      final response = await http.get(
        Uri.parse('$baseUrl/admin/ktp/all'),
        headers: headers,
      );

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
            errorData['error'] ?? 'Gagal mengambil data verifikasi');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getPendingKTPVerifications() async {
    try {
      final headers = await _getHeaders();
      print('🌐 [API] GET $baseUrl/admin/ktp/pending');

      final response = await http.get(
        Uri.parse('$baseUrl/admin/ktp/pending'),
        headers: headers,
      );

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'] ?? [];
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
            errorData['error'] ?? 'Gagal mengambil data verifikasi');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> approveKTPVerification(int userId) async {
    try {
      final headers = await _getHeaders();
      print('🌐 [API] PATCH $baseUrl/admin/ktp/$userId/approve');

      final response = await http.patch(
        Uri.parse('$baseUrl/admin/ktp/$userId/approve'),
        headers: headers,
      );

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Gagal menyetujui verifikasi');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> rejectKTPVerification(int userId, String reason) async {
    try {
      final headers = await _getHeaders();
      print('🌐 [API] PATCH $baseUrl/admin/ktp/$userId/reject');

      final response = await http.patch(
        Uri.parse('$baseUrl/admin/ktp/$userId/reject'),
        headers: headers,
        body: json.encode({'reason': reason}),
      );

      print('📥 [API] Response status: ${response.statusCode}');

      if (response.statusCode != 200) {
        final errorData = json.decode(response.body);
        throw Exception(errorData['error'] ?? 'Gagal menolak verifikasi');
      }
    } catch (e) {
      rethrow;
    }
  }
}
