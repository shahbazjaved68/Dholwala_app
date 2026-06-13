// lib/services/order_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Create a new order
  Future<bool> createOrder({
    required String fullName,
    required String email,
    required String phone,
    required String category,
    String? customFunctionName,
    required String venue,
  }) async {
    try {
      if (currentUserId == null) {
        throw Exception('User not logged in');
      }

      // Generate a new document reference to get auto-generated ID
      final orderRef = _firestore.collection('orders').doc();

      final order = UserOrderModel(
        orderId: orderRef.id,
        userId: currentUserId!,
        fullName: fullName,
        email: email,
        phone: phone,
        category: category,
        customFunctionName: customFunctionName,
        venue: venue,
        orderDate: DateTime.now(),
        status: 'pending',
      );

      await orderRef.set(order.toMap());
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get user's full name from Firestore users collection
  Future<String> getUserFullName() async {
    try {
      if (currentUserId == null) return '';

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data();
        return data?['fullName'] as String? ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  // Get user's phone from Firestore users collection
  Future<String> getUserPhone() async {
    try {
      if (currentUserId == null) return '';

      final userDoc = await _firestore
          .collection('users')
          .doc(currentUserId)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data();
        return data?['phone'] as String? ?? '';
      }
      return '';
    } catch (e) {
      return '';
    }
  }

  // Get user's email from Firebase Auth
  String getUserEmail() {
    return _auth.currentUser?.email ?? '';
  }

  // Get all orders for current user
  Future<List<UserOrderModel>> getUserOrders() async {
    try {
      if (currentUserId == null) return [];

      final querySnapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('orderDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => UserOrderModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete order
  Future<bool> deleteOrder(String orderId) async {
    try {
      await _firestore.collection('orders').doc(orderId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }
}