// lib/providers/order_provider.dart
import 'package:flutter/material.dart';
import '../data/services/api_service.dart';
import '../data/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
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
      _orders = await _apiService.getMyOrders();
      _error = null;
    } catch (e) {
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
      await _apiService.cancelOrder(orderId);
      
      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: OrderStatus.cancelled);
        notifyListeners();
      }
      
      return true;
    } catch (e) {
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