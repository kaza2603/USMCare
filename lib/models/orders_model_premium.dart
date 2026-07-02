import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class OrdersModelPremium with ChangeNotifier {
  // Order
  final String sharedOrderId;

  final Timestamp orderDate;
  final String orderStatus;
  final String totalPrice;
  // User
  final String userId;
  final String firstName;
  final String lastName;
  final String streetName;
  final String zipCode;
  final String city;
  final String phoneNumber;

  OrdersModelPremium({
    // Order
    required this.sharedOrderId,
    required this.orderDate,
    required this.orderStatus,
    required this.totalPrice,
    // User
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.streetName,
    required this.zipCode,
    required this.city,
    required this.phoneNumber,
  });
}

//////////
class SubOrdersModel with ChangeNotifier {
  // Order
  final String sharedOrderId;
  final String localOrderId;
  final String quantity;
  // Product
  final String productId;
  final String title;
  final String productPrice;
  final String imageUrl;
  SubOrdersModel({
    // Order
    required this.sharedOrderId,
    required this.localOrderId,
    required this.quantity,
    // Product
    required this.productId,
    required this.title,
    required this.productPrice,
    required this.imageUrl,
  });
}
