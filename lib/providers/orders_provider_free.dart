import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/order_model_free.dart';

class OrdersProviderFree with ChangeNotifier {
  final List<OrdersModelFree> _orders = [];
  List<OrdersModelFree> get getOrders {
    return [..._orders];
  }

  Future<void> fetchOrders() async {
    // log("message");
    final FirebaseAuth auth = FirebaseAuth.instance;
    User? user = auth.currentUser;
    var uid = user!.uid;
    // print('the user Id is equal to $_uid');
    try {
      await FirebaseFirestore.instance
          .collection('ordersFree')
          .where('userId', isEqualTo: uid)
          // .orderBy('orderDate', descending: false)
          .get()
          .then((QuerySnapshot ordersSnapshot) {
        _orders.clear();
        for (var element in ordersSnapshot.docs) {
          // print('element.get(productBrand), ${element.get('productBrand')}');
          _orders.insert(
              0,
              OrdersModelFree(
                orderId: element.get('orderId'),
                productId: element.get('productId'),
                userId: element.get('userId'),
                price: element.get('price').toString(),
                productTitle: element.get('productTitle').toString(),
                quantity: element.get('quantity').toString(),
                imageUrl: element.get('imageUrl'),
                userName: element.get('userName'),
                orderDate: element.get('orderDate'),
              ));
        }
        for (var i in _orders) {
          log("message $i");
        }
      });
    } catch (error) {
      log('Printing error while fetching order $error');
      rethrow;
    }
    // notifyListeners();
  }
}
