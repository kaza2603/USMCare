import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:uuid/uuid.dart';

import '../models/cart_model.dart';
import '../models/products_model.dart';
import '../services/global_method.dart';
import 'products_provider.dart';

class CartProvider with ChangeNotifier {
  // #######################################################
  // ###################### Firebase #######################
  // #######################################################

  final _auth = FirebaseAuth.instance;
  final collection = FirebaseFirestore.instance.collection('users');
  Future<void> addToCartOnline(
      {required String productId,
      required int q,
      required BuildContext context}) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: 'No user found, please login first',
        context: context,
        isError: true,
        fct: () {},
      );
      return;
    }
    final uid = user.uid;
    final cartId = const Uuid().v4();
    try {
      await collection.doc(uid).update({
        'userCart': FieldValue.arrayUnion([
          {
            "cartId": cartId,
            'productId': productId,
            'quantity': q,
          }
        ]),
      });
      await fetchCart();
      await Fluttertoast.showToast(
        msg: "Item has been added to your cart",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.CENTER,
      );
    } on FirebaseException catch (error) {
      await GlobalMethods.warningOrErrorDialog(
        subtitle: error.message.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    } catch (error) {
      await GlobalMethods.warningOrErrorDialog(
        subtitle: error.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    }
  }

  Future<void> fetchCart() async {
    if (kDebugMode) {
      print('its is called');
    }

    User? user = _auth.currentUser;
    if (user == null) {
      _cartItems.clear();
      return;
    }
    try {
      final DocumentSnapshot userDoc = await collection.doc(user.uid).get();
      final data = userDoc.data() as Map<String, dynamic>?;
      if (data == null || !data.containsKey('userCart')) {
        if (kDebugMode) {
          print('userCart field does not exist in the document');
        }
        return;
      }
      final leng = userDoc.get('userCart').length;
      for (int index = 0; index < leng; index++) {
        _cartItems.putIfAbsent(
          userDoc.get('userCart')[index]['productId'],
          () =>
              // CartModel.fromFirestore(userDoc)

              CartModel(
            cartId: userDoc.get('userCart')[index]['cartId'],
            productId: userDoc.get('userCart')[index]['productId'],
            quantity: userDoc.get('userCart')[index]['quantity'],
          ),
        );
      }
    } catch (err) {
      rethrow;
    }
    notifyListeners();
  }

  Future<void> updateQuantityFromFirebase(
      {required String productId,
      required int qty,
      required String cartId}) async {
    _cartItems.update(
      productId,
      (exitingCartItem) => CartModel(
        cartId: exitingCartItem.cartId,
        productId: exitingCartItem.productId,
        quantity: qty,
      ),
    );
    Map<String, dynamic> cartItemsJson = _cartItems.map((key, cartModel) {
      return MapEntry(key, cartModel.toJson());
    });
    // log("cartItemsJson ${cartItemsJson}");
    User? user = _auth.currentUser;
    // Clear the cart before pushing the new map
    await collection.doc(user!.uid).update(
      {
        'userCart': [], // FieldValue.delete()
      },
    );
    cartItemsJson.forEach((key, value) async {
      await collection.doc(user.uid).update(
        {
          'userCart': FieldValue.arrayUnion([value]),
        },
      );
    });
    await fetchCart();
    notifyListeners();
  }

  Future<void> removeCartItemFromFirebase(
      {required String cartId,
      required String productId,
      required int qty}) async {
    User? user = _auth.currentUser;
    await collection.doc(user!.uid).update(
      {
        'userCart': FieldValue.arrayRemove(
          [
            {
              'cartId': cartId,
              'productId': productId,
              'quantity': qty,
            }
          ],
        )
      },
    );
    _cartItems.remove(productId);
    await fetchCart();

    // await fetchCart();
    notifyListeners();
  }

  // #######################################################
  // ###################### Local #######################
  // #######################################################

  final Map<String, CartModel> _cartItems = {};

  Map<String, CartModel> get getCartItems {
    return {..._cartItems};
  }

  Future<void> clearCartFromFirebase() async {
    User? user = _auth.currentUser;
    try {
      await collection.doc(user!.uid).update(
        {
          'userCart': [], // FieldValue.delete()
        },
      );
      _cartItems.clear();
    } catch (error) {
      rethrow;
    }
    notifyListeners();
  }

  bool isProdInCart({required String productId}) {
    return _cartItems.containsKey(productId);
  }

  double getTotal({required ProductsProvider productsProvider}) {
    double total = 0.0;
    _cartItems.forEach((key, value) {
      final ProductModel? getCurrProduct =
          productsProvider.findByProdId(value.productId);
      if (getCurrProduct == null) {
        total += 0;
      } else {
        total += double.parse(getCurrProduct.productPrice.replaceAll(',', '')) *
            value.quantity;
      }
    });
    return total;
  }

  int getQTY({required ProductsProvider productsProvider}) {
    int totalQTY = 0;
    _cartItems.forEach((key, value) {
      totalQTY += value.quantity;
    });
    return totalQTY;
  }

  void reduceItemByOne(
    String productId,
  ) {
    if (_cartItems.containsKey(productId)) {
      _cartItems.update(
        productId,
        (exitingCartItem) => CartModel(
          cartId: exitingCartItem.cartId,
          productId: productId,
          quantity: exitingCartItem.quantity - 1,
        ),
      );
    }
    notifyListeners();
  }

  Future<void> clearLocalCart() async {
    _cartItems.clear();

    notifyListeners();
  }

  void addProductToCart({
    required String productId,
  }) {
    _cartItems.putIfAbsent(
        productId,
        () => CartModel(
              cartId: DateTime.now().toString(),
              productId: productId,
              quantity: 1,
            ));

    notifyListeners();
  }
}
