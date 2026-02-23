// lib/providers/admin_provider.dart - HAPUS CHAT METHODS
import 'package:flutter/foundation.dart';
import '../data/services/api_service.dart';
import '../data/models/order_model.dart';
import '../data/models/animal_model.dart';

class AdminProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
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
      _orders = await _apiService.getAdminOrders();
      _error = null;
    } catch (e) {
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
      await _apiService.acceptOrder(orderId);
      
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
      await _apiService.rejectOrder(orderId);
      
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
      _animals = await _apiService.getAnimals();
      _error = null;
    } catch (e) {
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
      final createdAnimal = await _apiService.createAnimal(animal);
      _animals.add(createdAnimal);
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
      final updatedAnimal = await _apiService.updateAnimal(id, animal);
      
      final index = _animals.indexWhere((a) => a.id == id);
      if (index != -1) {
        _animals[index] = updatedAnimal;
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
      await _apiService.deleteAnimal(id);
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