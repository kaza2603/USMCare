import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/orders_model_premium.dart';
import '../services/global_method.dart';

class OrdersProviderPremium with ChangeNotifier {
  //  Variables
  List ordersIdList = [];
  List<OrdersModelPremium> ordersList = [];
  List<SubOrdersModel> subOrdersList = [];

  //  Getters
  List<String> get getOrdersId {
    return [...ordersIdList];
  }

  List<SubOrdersModel> get getSubOrdersList {
    return [...subOrdersList];
  }

  List<OrdersModelPremium> get getOrdersList {
    return [...ordersList];
  }

  // Getter Functions
  String gettimeAgoFromTimeStamp({required Timestamp timestamp}) {
    String formattedTime =
        GlobalMethods.timeAgoFromTimeStamp(timestamp: timestamp);
    notifyListeners();
    return formattedTime;
  }

  List<SubOrdersModel> getSubOrdersBySharedOrderId(
      {required String sharedOrderId}) {
    return subOrdersList
        .where((subOrder) => subOrder.sharedOrderId == sharedOrderId)
        .toList();
  }

  List<OrdersModelPremium> getFilteredOrders({required String orderStatus}) {
    if (orderStatus.toLowerCase() == "all orders") {
      return ordersList;
    } else {
      return ordersList
          // .where((order) => order.sharedOrderId == sharedOrderId)
          .where((orders) =>
              orders.orderStatus.toLowerCase() == orderStatus.toLowerCase())
          .toList();
    }
  }

  // ordersList.where((element) =>
  //     element.orderStatus.toLowerCase() == "in-process".toLowerCase());

  // Functions
  Future<void> fetchOrders() async {
    // log("fetchOrders is called");
    try {
      final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
      final User? user = firebaseAuth.currentUser;

      if (user == null) {
        log("user is null in orders");
        // GlobalMethods.errorDialog(
        //     subtitle: 'No user found, please login first', context: context);
        return;
      }
      // Fetch the orders list
      final userCollection =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final DocumentSnapshot userDoc = await userCollection.get();
      final userDocDict = userDoc.data() as Map<String, dynamic>?;

      ordersIdList =
          userDocDict!.containsKey("ordersId") ? userDoc.get("ordersId") : [];

      ordersList.clear();
      // Get the shared orders
      final userOrders = await FirebaseFirestore.instance
          .collection('ordersPremium')
          .where('userId', isEqualTo: user.uid)
          .orderBy('orderDate', descending: false)
          .get();
      for (var element in userOrders.docs) {
        // log("element ${element.get("sharedOrderId")}");
        ordersList.insert(
          0,
          OrdersModelPremium(
            sharedOrderId: element.get("sharedOrderId"),
            orderDate: element.get("orderDate"),
            orderStatus: element.get("orderStatus"),
            totalPrice: element.get("totalPrice").toString(),
            userId: element.get("userId"),
            firstName: element.get("firstName"),
            lastName: element.get("lastName"),
            streetName: element.get("streetName"),
            zipCode: element.get("zipCode"),
            city: element.get("city"),
            phoneNumber: element.get("phoneNumber"),
          ),
        );
      }

      subOrdersList.clear();
      for (var orderId in ordersIdList) {
        // log("orderId $orderId");
        // Fetch the orders by id
        final userSubOrders = await FirebaseFirestore.instance
            .collection('ordersPremium')
            .doc(orderId.toString())
            .collection("suborders")
            .where("sharedOrderId", isEqualTo: orderId)
            .get();
        //

        for (var element in userSubOrders.docs) {
          // log("element.get('sharedOrderId') ${element.get('sharedOrderId')}");
          subOrdersList.insert(
            0,
            SubOrdersModel(
              sharedOrderId: element.get('sharedOrderId'),
              localOrderId: element.get('localOrderId'),
              quantity: element.get('quantity').toString(),
              productId: element.get('productId'),
              title: element.get('title'),
              productPrice: element.get('productPrice'),
              imageUrl: element.get('imageUrl'),
            ),
          );
          // log("element.get('title') ${element.get('title')}");
        }
      }
      // notifyListeners();
    } catch (error) {
      log("error $error");
      rethrow;
    }
  }

  Stream<List<OrdersModelPremium>> fetchOrdersStream() async* {
    final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    final User? user = firebaseAuth.currentUser;

    if (user == null) {
      log("user is null in orders");
      // GlobalMethods.errorDialog(
      //     subtitle: 'No user found, please login first', context: context);
      return;
    }

    final userCollection =
        FirebaseFirestore.instance.collection('users').doc(user.uid);
    final DocumentSnapshot userDoc = await userCollection.get();
    final userDocDict = userDoc.data() as Map<String, dynamic>?;

    yield* FirebaseFirestore.instance
        .collection('ordersPremium')
        .where('userId', isEqualTo: user.uid)
        .orderBy('orderDate', descending: false)
        .snapshots()
        .asyncMap((snapshot) async {
      ordersList.clear();
      subOrdersList.clear();
      ordersIdList.clear();
      ordersIdList =
          userDocDict!.containsKey("ordersId") ? userDoc.get("ordersId") : [];

      for (var element in snapshot.docs) {
        ordersList.insert(
          0,
          OrdersModelPremium(
            sharedOrderId: element.get("sharedOrderId"),
            orderDate: element.get("orderDate"),
            orderStatus: element.get("orderStatus"),
            totalPrice: element.get("totalPrice").toString(),
            userId: element.get("userId"),
            firstName: element.get("firstName"),
            lastName: element.get("lastName"),
            streetName: element.get("streetName"),
            zipCode: element.get("zipCode"),
            city: element.get("city"),
            phoneNumber: element.get("phoneNumber"),
          ),
        );
      }

      for (var orderId in ordersIdList) {
        final userSubOrders = await FirebaseFirestore.instance
            .collection('ordersPremium')
            .doc(orderId.toString())
            .collection("suborders")
            .where("sharedOrderId", isEqualTo: orderId)
            .get();

        for (var element in userSubOrders.docs) {
          subOrdersList.insert(
            0,
            SubOrdersModel(
              sharedOrderId: element.get('sharedOrderId'),
              localOrderId: element.get('localOrderId'),
              quantity: element.get('quantity').toString(),
              productId: element.get('productId'),
              title: element.get('title'),
              productPrice: element.get('productPrice'),
              imageUrl: element.get('imageUrl'),
            ),
          );
        }
      }

      return ordersList;
    });
  }

  Stream<void> fetchOrdersStream1() async* {
    log("Changes");
    try {
      final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
      final User? user = firebaseAuth.currentUser;

      if (user == null) {
        log("user is null in orders");
        // GlobalMethods.errorDialog(
        //     subtitle: 'No user found, please login first', context: context);
        return;
      }

      // Fetch the orders list
      final userCollection =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final DocumentSnapshot userDoc = await userCollection.get();
      final userDocDict = userDoc.data() as Map<String, dynamic>?;

      ordersIdList =
          userDocDict!.containsKey("ordersId") ? userDoc.get("ordersId") : [];

      ordersList.clear();
      // Get the shared orders
      final userOrders = await FirebaseFirestore.instance
          .collection('ordersPremium')
          .where('userId', isEqualTo: user.uid)
          .orderBy('orderDate', descending: false)
          .get();

      for (var element in userOrders.docs) {
        ordersList.insert(
          0,
          OrdersModelPremium(
            sharedOrderId: element.get("sharedOrderId"),
            orderDate: element.get("orderDate"),
            orderStatus: element.get("orderStatus"),
            totalPrice: element.get("totalPrice").toString(),
            userId: element.get("userId"),
            firstName: element.get("firstName"),
            lastName: element.get("lastName"),
            streetName: element.get("streetName"),
            zipCode: element.get("zipCode"),
            city: element.get("city"),
            phoneNumber: element.get("phoneNumber"),
          ),
        );
      }

      subOrdersList.clear();
      for (var orderId in ordersIdList) {
        // Fetch the orders by id
        final userSubOrders = await FirebaseFirestore.instance
            .collection('ordersPremium')
            .doc(orderId.toString())
            .collection("suborders")
            .where("sharedOrderId", isEqualTo: orderId)
            .get();
        for (var element in userSubOrders.docs) {
          subOrdersList.insert(
            0,
            SubOrdersModel(
              sharedOrderId: element.get('sharedOrderId'),
              localOrderId: element.get('localOrderId'),
              quantity: element.get('quantity').toString(),
              productId: element.get('productId'),
              title: element.get('title'),
              productPrice: element.get('productPrice'),
              imageUrl: element.get('imageUrl'),
            ),
          );
        }
      }

      // return Stream.empty();
    } catch (error) {
      log("error $error");
      rethrow;
    }
  }

  bool hasPurshased({required String prodId}) {
    bool bought = subOrdersList.any((element) => element.productId == prodId);
    return bought;
  }

  // Future<List<OrdersModelPremium>> fetchAddresses() async {
  //   final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  //   final User? user = firebaseAuth.currentUser;
  //   if (user == null) {
  //     // GlobalMethods.errorDialog(
  //     //     subtitle: 'No user found, please login first', context: context);
  //     return addressesList;
  //   }
  //   try {
  //     final userDocRef =
  //         FirebaseFirestore.instance.collection('users').doc(user.uid);
  //     final addressesCollectionRef = userDocRef
  //         .collection('addresses')
  //         .orderBy('createdAt', descending: false);

  //     final addressesQuerySnapshot = await addressesCollectionRef.get();

  //     if (addressesQuerySnapshot.docs.isEmpty) {
  //       // Subcollection doesn't exist, handle it here
  //     } else {
  //       // Subcollection exists, loop through the documents and do something
  //       addressesList.clear();
  //       for (final addressDoc in addressesQuerySnapshot.docs) {
  //         final addressData = addressDoc.data();
  //         // log("addressData ${addressData}");
  //         // log("id is ${addressDoc.id}");
  //         addressesList.insert(
  //           0,
  //           OrdersModelPremium(
  //             id: addressDoc.id,
  //             addressTitle: addressData["title"],
  //             firstName: addressData["firstName"],
  //             lastName: addressData["lastName"],
  //             streetName: addressData["streetName"],
  //             zipCode: addressData["zipCode"],
  //             city: addressData["city"],
  //             phoneNumber: addressData["phoneNumber"],
  //             createdAt: addressData["createdAt"],
  //           ),
  //         );
  //       }
  //     }
  //     notifyListeners();
  //     return addressesList;
  //   } catch (error) {
  //     log("an error occurec $error");
  //     rethrow;
  //   }
  // }
}
