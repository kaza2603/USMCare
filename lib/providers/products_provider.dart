import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import '../models/products_model.dart';
import '../models/rating_model.dart';

class ProductsProvider with ChangeNotifier {
  final List<ProductModel> _products = [];
  List<ProductModel> get getProducts {
    // _products = localProds;
    return [..._products];
  }

  final productsDB = FirebaseFirestore.instance.collection('products');

  ProductModel? findByProdId(String productId) {
    if (_products.where((element) => element.productId == productId).isEmpty) {
      return null;
    }
    return _products.firstWhere((element) => element.productId == productId);
  }

  List<ProductModel> findByCategory({required String categoryName}) {
    List<ProductModel> categoryList = _products
        .where((element) => element.productCategory
            .toLowerCase()
            .contains(categoryName.toLowerCase()))
        .toList();
    return categoryList;
  }

  List<ProductModel> searchQuery(
      {required String searchText, required List<ProductModel> list}) {
    List<ProductModel> searchList = list
        .where(
          (element) => element.productTitle.toLowerCase().contains(
                searchText.toLowerCase(),
              ),
        )
        .toList();
    return searchList;
  }

  Future<List<ProductModel>> fetchProducts({String? category}) async {
    try {
      await productsDB.get().then((QuerySnapshot productsSnapshot) {
        _products.clear();
        // _products = localProds;
        // _products = [];
        for (var element in productsSnapshot.docs) {
          // print('element.get(productBrand), ${element.get('productBrand')}');
          _products.insert(
            0,
            ProductModel.fromFirestore(element),
          );
        }
      });
      notifyListeners();
      if (category == null) {
        return _products;
      } else {
        return findByCategory(categoryName: category);
      }
    } catch (error) {
      rethrow;
    }
  }

  Stream<List<ProductModel>> fetchProductsStream({String? category}) {
    // log("message");
    try {
      if (category == null) {
        return productsDB.snapshots().map((snapshot) {
          _products.clear();
          for (var element in snapshot.docs) {
            _products.insert(
              0,
              ProductModel.fromFirestore(element),
            );
          }
          return _products;
        });
      } else {
        return productsDB
            .where('productCategory', isEqualTo: category)
            .snapshots()
            .map((snapshot) {
          _products.clear();
          for (var element in snapshot.docs) {
            _products.insert(
              0,
              ProductModel.fromFirestore(element),
            );
          }
          return _products;
        });
      }
    } catch (error) {
      rethrow;
    }
  }

// Ratings

  Future<void> submitRating({
    required int ratingValue,
    required String comment,
    required String productId,
    required String userName,
    required String userImage,
  }) async {
    log("productId $productId");
    final ratingsRef = FirebaseFirestore.instance.collection('ratings');
    final productRef =
        FirebaseFirestore.instance.collection('products').doc(productId);
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) {
      // If user is not signed in, show an error message or navigate to login page
      return;
    }

    // Check if user has already submitted a rating for this product
    final existingRatingQuerySnapshot = await ratingsRef
        .where('productId', isEqualTo: productId)
        .where('userId', isEqualTo: user.uid)
        .get();
    if (existingRatingQuerySnapshot.docs.isNotEmpty) {
      // User has already submitted a rating, update the existing rating
      final existingRatingDoc = existingRatingQuerySnapshot.docs.first;
      try {
        await existingRatingDoc.reference.update({
          'ratingValue': ratingValue,
          'comment': comment,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (error) {
        rethrow;
      }
    } else {
      // User has not submitted a rating, create a new rating
      final ratingData = {
        'productId': productId,
        'userId': user.uid,
        "userName": userName,
        "userImage": userImage,
        'ratingValue': ratingValue,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      };

      try {
        await ratingsRef.add(ratingData);
      } catch (error) {
        rethrow;
      }
    }

    // Update product average rating and number of ratings
    final ratingsQuerySnapshot =
        await ratingsRef.where('productId', isEqualTo: productId).get();
    final ratings = ratingsQuerySnapshot.docs
        .map((doc) => Rating.fromJson(doc.data()))
        .toList();
    final totalRatings = ratings.length;
    final totalRatingValue =
        ratings.fold<int>(0, (sum, rating) => sum + rating.ratingValue);
    final averageRating = totalRatingValue / totalRatings;
    await productRef.update({
      'averageRating': averageRating,
      'numberOfRatings': totalRatings,
      'ratings': ratings.map((rating) => rating.toJson()).toList(),
    });

    // Update local state with new average rating and number of ratings
    // this.averageRating = averageRating;
    // this.numberOfRatings = totalRatings;
    // this.ratings = ratings;
    notifyListeners();
  }

  // ...

  Future<List<Rating>> fetchProductRatings(String productId) async {
    // log("fetchProductRatings in provider is called");
    try {
      final ratingsRef = FirebaseFirestore.instance.collection('ratings');
      final ratingsQuerySnapshot = await ratingsRef
          .where('productId', isEqualTo: productId)
          .orderBy('createdAt', descending: true)
          .get();
      final ratings = ratingsQuerySnapshot.docs
          .map((doc) => Rating.fromJson(doc.data()))
          .toList();
      return ratings;
    } catch (error) {
      rethrow;
    }
  }

//   Stream<List<ProductModel>> fetchProductsStream({String? category}) {
//   if (category == null) {
//     return productsDB.snapshots().map((snapshot) {
//       _products.clear();
//       for (var element in snapshot.docs) {
//         _products.insert(
//           0,
//           ProductModel.fromFirestore(element),
//         );
//       }
//       return _products;
//     }).handleError((error) {
//       print('Error fetching products: $error');
//     }).asBroadcastStream();
//   } else {
//     return productsDB
//         .where('productCategory', isEqualTo: category)
//         .snapshots()
//         .map((snapshot) {
//       _products.clear();
//       for (var element in snapshot.docs) {
//         _products.insert(
//           0,
//           ProductModel.fromFirestore(element),
//         );
//       }
//       return _products;
//     }).handleError((error) {
//       print('Error fetching products: $error');
//     }).asBroadcastStream();
//   }
// }
}
