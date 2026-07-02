import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

import '../models/wishlist_model.dart';
import '../services/global_method.dart';

class WishlistProvider with ChangeNotifier {
  final Map<String, WishlistModel> _wishlistItems = {};

  Map<String, WishlistModel> get getWishlistItems {
    return _wishlistItems;
  }

  bool isProdInWishlist({required String productId}) {
    return _wishlistItems.containsKey(productId);
  }

  // void addRemoveProductToWishlist({required String productId}) {
  //   if (_wishlistItems.containsKey(productId)) {
  //     removeOneItem(productId);
  //   } else {
  //     _wishlistItems.putIfAbsent(
  //         productId,
  //         () => WishlistModel(
  //             id: DateTime.now().toString(), productId: productId));
  //   }
  //   notifyListeners();
  // }

  // Firebase
  final userCollection = FirebaseFirestore.instance.collection('users');

  Future<Map<String, WishlistModel>?> fetchWishlist() async {
    // log("fetchWishlist is called");
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _wishlistItems.clear();
      // added carefull here
      // notifyListeners();
      return null;
    }
    try {
      final DocumentSnapshot userDoc = await userCollection.doc(user.uid).get();
      if (!userDoc.exists) {
        // added carefull here
        notifyListeners();
        return null;
      }
      final leng = userDoc.get('userWish').length;
      for (int i = 0; i < leng; i++) {
        _wishlistItems.putIfAbsent(
            userDoc.get('userWish')[i]['productId'],
            () => WishlistModel(
                  id: userDoc.get('userWish')[i]['wishlistId'],
                  productId: userDoc.get('userWish')[i]['productId'],
                ));
      }
    } catch (error) {
      rethrow;
    }
    // log("_wishlistItems ${_wishlistItems.values.toList()[0].productId}");
    notifyListeners();
    return _wishlistItems;
  }

  Future<void> removeOneItemFromFirebase({
    required String wishlistId,
    required String productId,
  }) async {
    final User? user = FirebaseAuth.instance.currentUser;
    await userCollection.doc(user!.uid).update({
      'userWish': FieldValue.arrayRemove([
        {
          'wishlistId': wishlistId,
          'productId': productId,
        }
      ])
    });
    _wishlistItems.remove(productId);
    await Fluttertoast.showToast(
      msg: "Item has been removed from your wishlist",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
    );
    await fetchWishlist();
    notifyListeners();
  }

  Future<void> clearWishlistFromFirebase() async {
    final User? user = FirebaseAuth.instance.currentUser;
    await userCollection.doc(user!.uid).update({
      'userWish': [],
    });
    _wishlistItems.clear();
    fetchWishlist();
    notifyListeners();
  }

  // LOCAL
  void clearLocalWishlist() {
    _wishlistItems.clear();
    notifyListeners();
  }

  Future<void> addToWishlist(
      {required String productId, required BuildContext context}) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: 'No user found, Please login first',
        context: context,
        isError: true,
        fct: () {},
      );
      return;
    }
    final wishlistId = const Uuid().v4();
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'userWish': FieldValue.arrayUnion([
          {
            'wishlistId': wishlistId,
            'productId': productId,
          }
        ])
      });
      await Fluttertoast.showToast(
        msg: "Item has been added to your wishlist",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
      );
    } catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    }
  }
}
