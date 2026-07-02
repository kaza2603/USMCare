import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CartModel with ChangeNotifier {
  final String cartId;
  final String productId;
  final int quantity;

  CartModel({
    required this.cartId,
    required this.productId,
    required this.quantity,
  });

  factory CartModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return CartModel(
      cartId: doc.id,
      productId: data['productId'] as String,
      quantity: data['quantity'] as int,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'cartId': cartId,
      'productId': productId,
      'quantity': quantity,
    };
  }
}
