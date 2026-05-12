// lib/providers/order_provider.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  List<OrderModel> _orders = [];
  Map<int, bool> _cancellingOrders = {};
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  bool isCancelling(int orderId) => _cancellingOrders[orderId] == true;
  
  // Load orders
  Future<void> loadMyOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not logged in');

      final List<dynamic> response = await _supabase
          .from('orders')
          .select('*, order_items(*, animals(*))')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      _orders = response.map((data) => OrderModel.fromJson(data)).toList();
      _error = null;
    } catch (e) {
      print('❌ Error loading orders: $e');
      _error = e.toString();
      _orders = [];
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  // Cancel order
  Future<bool> cancelOrder(int orderId) async {
    setState(() {
      _cancellingOrders[orderId] = true;
    });
    
    try {
      await _supabase
          .from('orders')
          .update({'status': 'cancelled'})
          .eq('id', orderId);
      
      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: OrderStatus.cancelled);
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      print('❌ Error cancelling order: $e');
      return false;
    } finally {
      setState(() {
        _cancellingOrders[orderId] = false;
      });
    }
  }
  
  // Helper untuk update state
  void setState(VoidCallback fn) {
    fn();
    notifyListeners();
  }
}