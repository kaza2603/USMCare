import 'package:flutter/cupertino.dart';

import '../services/assets_manager.dart';

class CategoriesModel with ChangeNotifier {
  final String id, name, image;

  CategoriesModel({required this.id, required this.name, required this.image});
}

List<CategoriesModel> categoriesList = [
  CategoriesModel(
    id: "Phones",
    image: AssetsManager.mobiles,
    name: "Phones",
  ),
  CategoriesModel(
    id: "Laptops",
    image: AssetsManager.pc,
    name: "Laptops",
  ),
  CategoriesModel(
    id: "Electronics",
    image: AssetsManager.electronics,
    name: "Electronics",
  ),
  CategoriesModel(
    id: "Watches",
    image: AssetsManager.watch,
    name: "Watches",
  ),
  CategoriesModel(
    id: "Clothes",
    image: AssetsManager.fashion,
    name: "Clothes",
  ),
  CategoriesModel(
    id: "Shoes",
    image: AssetsManager.shoes,
    name: "Shoes",
  ),
  CategoriesModel(
    id: "Books",
    image: AssetsManager.book,
    name: "Books",
  ),
  CategoriesModel(
    id: "Cosmetics",
    image: AssetsManager.cosmetics,
    name: "Cosmetics",
  ),
];
