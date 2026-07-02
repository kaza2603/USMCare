import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'rating_model.dart';

class ProductModel with ChangeNotifier {
  final String productId,
      productTitle,
      productPrice,
      // productBrand,
      productCategory,
      productDescription,
      productImage,
      productQuantity;
  Timestamp? createdAt;
  double? averageRating;
  int? numberOfRatings;
  List<Rating> ratings;

  ProductModel({
    required this.productId,
    required this.productTitle,
    required this.productPrice,
    // required this.productBrand,
    required this.productCategory,
    required this.productDescription,
    required this.productImage,
    required this.productQuantity,
    this.createdAt,
    this.averageRating,
    this.numberOfRatings,
    this.ratings = const [],
  });

  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    List<dynamic>? ratingData = data['ratings'];
    ratingData ??= [];
    List<Rating> ratings = ratingData.map((rating) {
      return Rating.fromJson(rating);
    }).toList();
    return ProductModel(
      productId: data['productId'],
      productTitle: data['productTitle'],
      productPrice: data['productPrice'],
      productCategory: data['productCategory'],
      productDescription: data['productDescription'],
      productImage: data['productImage'],
      productQuantity: data['productQuantity'],
      createdAt: data['createdAt'],
      averageRating: data['averageRating']?.toDouble() ?? 0.0,
      numberOfRatings: data['numberOfRatings'] ?? 0,
      ratings: ratings,
    );
  }
}
