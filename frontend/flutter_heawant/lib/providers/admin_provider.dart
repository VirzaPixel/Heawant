// lib/providers/admin_provider.dart
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/order_model.dart';
import '../data/models/animal_model.dart';

class AdminProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  List<OrderModel> _orders = [];
  List<AnimalModel> _animals = [];
  bool _isLoading = false;
  String? _error;
  
  List<OrderModel> get orders => _orders;
  List<AnimalModel> get animals => _animals;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Orders
  Future<void> fetchAdminOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Fetch orders with related items and animal data
      final List<dynamic> response = await _supabase
          .from('orders')
          .select('*, order_items(*, animals(*))')
          .order('created_at', ascending: false);
          
      _orders = response.map((data) => OrderModel.fromJson(data)).toList();
      _error = null;
    } catch (e) {
      print('❌ Error fetching admin orders: $e');
      _error = e.toString();
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> acceptOrder(int orderId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _supabase
          .from('orders')
          .update({'status': 'accepted'})
          .eq('id', orderId);
      
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: OrderStatus.accepted);
      }
      
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> rejectOrder(int orderId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _supabase
          .from('orders')
          .update({'status': 'rejected'})
          .eq('id', orderId);
      
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(status: OrderStatus.rejected);
      }
      
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Animals
  Future<void> fetchAnimals() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final List<dynamic> response = await _supabase
          .from('animals')
          .select()
          .order('name');
          
      _animals = response.map((data) => AnimalModel.fromJson(data)).toList();
      _error = null;
    } catch (e) {
      print('❌ Error fetching animals: $e');
      _error = e.toString();
      _animals = [];
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> createAnimal(AnimalModel animal) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('animals')
          .insert({
            'name': animal.name,
            'type': animal.type,
            'age': animal.age,
            'color': animal.color,
            'body': animal.body,
            'weight': animal.weight,
            'height': animal.height,
            'price': animal.price,
            'stock': animal.stock,
            'image_url': animal.imageUrl,
          })
          .select()
          .single();
          
      _animals.add(AnimalModel.fromJson(response));
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> updateAnimal(int id, AnimalModel animal) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('animals')
          .update({
            'name': animal.name,
            'type': animal.type,
            'age': animal.age,
            'color': animal.color,
            'body': animal.body,
            'weight': animal.weight,
            'height': animal.height,
            'price': animal.price,
            'stock': animal.stock,
            'image_url': animal.imageUrl,
          })
          .eq('id', id)
          .select()
          .single();
      
      final index = _animals.indexWhere((a) => a.id == id);
      if (index != -1) {
        _animals[index] = AnimalModel.fromJson(response);
      }
      
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> deleteAnimal(int id) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _supabase
          .from('animals')
          .delete()
          .eq('id', id);
          
      _animals.removeWhere((animal) => animal.id == id);
      _error = null;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
