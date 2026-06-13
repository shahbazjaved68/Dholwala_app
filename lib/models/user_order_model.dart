// lib/models/user_order_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserOrderModel {
  final String orderId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String category;
  final String? customFunctionName; // Only for Custom category
  final String venue;
  final DateTime orderDate;
  final String status; // e.g., "pending", "confirmed", "completed"

  UserOrderModel({
    required this.orderId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.category,
    this.customFunctionName,
    required this.venue,
    required this.orderDate,
    this.status = "pending",
  });

  // Convert model to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'category': category,
      'customFunctionName': customFunctionName,
      'venue': venue,
      'orderDate': Timestamp.fromDate(orderDate),
      'status': status,
    };
  }

  // Create model from Firestore document
  factory UserOrderModel.fromMap(Map<String, dynamic> map, String docId) {
    return UserOrderModel(
      orderId: docId,
      userId: map['userId'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      category: map['category'] as String? ?? '',
      customFunctionName: map['customFunctionName'] as String?,
      venue: map['venue'] as String? ?? '',
      orderDate: (map['orderDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] as String? ?? 'pending',
    );
  }

  // Copy with method for updating fields
  UserOrderModel copyWith({
    String? orderId,
    String? userId,
    String? fullName,
    String? email,
    String? phone,
    String? category,
    String? customFunctionName,
    String? venue,
    DateTime? orderDate,
    String? status,
  }) {
    return UserOrderModel(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      category: category ?? this.category,
      customFunctionName: customFunctionName ?? this.customFunctionName,
      venue: venue ?? this.venue,
      orderDate: orderDate ?? this.orderDate,
      status: status ?? this.status,
    );
  }
}