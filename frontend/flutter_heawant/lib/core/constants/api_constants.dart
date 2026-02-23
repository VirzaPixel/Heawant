import 'app_constants.dart';

class ApiConstants {
  static String get baseUrl => AppConstants.baseUrl;

  // Auth
  static String get register => '$baseUrl/register';
  static String get login => '$baseUrl/login';
  static String get profile => '$baseUrl/profile';

  // Animals
  static String get animals => '$baseUrl/animals';
  static String animalDetail(int id) => '$baseUrl/animals/$id';

  // Orders
  static String get orders => '$baseUrl/orders';
  static String get myOrders => '$baseUrl/orders/me';
  static String cancelOrder(int id) => '$baseUrl/orders/cancel/$id';
  static String orderDetail(int id) => '$baseUrl/orders/$id';

  // Chat
  static String get sendChat => '$baseUrl/chat';
  static String chatByOrder(int orderId) => '$baseUrl/chat/order/$orderId';
  static String get chatOrders => '$baseUrl/chat/orders';
  static String get adminChat => '$baseUrl/chat/admin';
  static String get sendAdminChat => '$baseUrl/chat/admin';
  static String markAsRead(int orderId) => '$baseUrl/chat/order/$orderId/read';

  // Admin
  static String get adminAnimals => '$baseUrl/admin/animals';
  static String adminAnimalDetail(int id) => '$baseUrl/admin/animals/$id';
  static String get adminOrders => '$baseUrl/admin/orders';
  static String acceptOrder(int id) => '$baseUrl/admin/orders/$id/accept';
  static String rejectOrder(int id) => '$baseUrl/admin/orders/$id/reject';
  static String adminOrderDetail(int id) => '$baseUrl/admin/orders/$id';

  // Admin Chat
  static String get adminChats => '$baseUrl/chat/admin';
  static String adminUserChats(int userId) =>
      '$baseUrl/admin/chats/user/$userId';
  static String get adminChatReply => '$baseUrl/admin/chats/reply';
}
