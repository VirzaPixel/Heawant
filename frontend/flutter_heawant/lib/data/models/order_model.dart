import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'animal_model.dart';

enum OrderStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}

class OrderItem {
  final int id;
  final int orderId;
  final int animalId;
  final int quantity;
  final AnimalModel animal;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.animalId,
    required this.quantity,
    required this.animal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['ID'] ?? json['id'] ?? 0,
      orderId: json['OrderID'] ?? json['order_id'] ?? json['orderId'] ?? 0,
      animalId: json['AnimalID'] ?? json['animal_id'] ?? json['animalId'] ?? 0,
      quantity: json['Quantity'] ?? json['quantity'] ?? 1,
      animal: AnimalModel.fromJson(json['Animal'] ?? json['animal'] ?? json['animals'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'animal_id': animalId,
      'quantity': quantity,
      'animal': animal.toJson(),
    };
  }
}

class OrderModel {
  final int id;
  final String userId;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItem> orderItems;
  final double totalAmount;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.orderItems,
    required this.totalAmount,
  });

  // TAMBAH FACTORY METHOD fromJson
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Parse status string ke enum
    OrderStatus parseStatus(String statusStr) {
      switch (statusStr.toLowerCase()) {
        case 'pending':
          return OrderStatus.pending;
        case 'accepted':
          return OrderStatus.accepted;
        case 'rejected':
          return OrderStatus.rejected;
        case 'cancelled':
          return OrderStatus.cancelled;
        default:
          return OrderStatus.pending;
      }
    }

    // Parse order items
    List<OrderItem> parseOrderItems(dynamic itemsJson) {
      if (itemsJson is List) {
        return itemsJson.map((item) => OrderItem.fromJson(item)).toList();
      }
      return [];
    }

    // Parse date
    DateTime parseDate(dynamic dateStr) {
      if (dateStr == null) return DateTime.now();
      try {
        return DateTime.parse(dateStr.toString()).toLocal();
      } catch (e) {
        return DateTime.now();
      }
    }

    return OrderModel(
      id: json['ID'] ?? json['id'] ?? 0,
      userId: (json['UserID'] ?? json['user_id'] ?? json['userId'] ?? '').toString(),
      status: parseStatus(json['Status'] ?? json['status'] ?? 'pending'),
      createdAt: parseDate(json['CreatedAt'] ?? json['created_at'] ?? json['createdAt']),
      updatedAt: parseDate(json['UpdatedAt'] ?? json['updated_at'] ?? json['updatedAt']),
      orderItems: parseOrderItems(json['OrderItems'] ?? json['order_items'] ?? json['items'] ?? []),
      totalAmount: (json['TotalAmount'] ?? json['total_amount'] ?? json['totalAmount'] ?? 0.0).toDouble() > 0 
          ? (json['TotalAmount'] ?? json['total_amount'] ?? json['totalAmount'] ?? 0.0).toDouble() 
          : parseOrderItems(json['OrderItems'] ?? json['order_items'] ?? json['items'] ?? [])
              .fold(0.0, (sum, item) => sum + (item.animal.price * item.quantity)),
    );
  }

  // TAMBAH METHOD toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'order_items': orderItems.map((item) => item.toJson()).toList(),
      'total_amount': totalAmount,
    };
  }

  OrderModel copyWith({
    int? id,
    String? userId,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<OrderItem>? orderItems,
    double? totalAmount,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      orderItems: orderItems ?? this.orderItems,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  // Helper methods
  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.accepted:
        return 'Diterima';
      case OrderStatus.rejected:
        return 'Ditolak';
      case OrderStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.accepted:
        return Colors.green;
      case OrderStatus.rejected:
        return Colors.red;
      case OrderStatus.cancelled:
        return Colors.grey;
    }
  }

  String get formattedDate {
    return DateFormat('dd MMM yyyy, HH:mm').format(createdAt);
  }
}