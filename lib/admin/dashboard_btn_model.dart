import 'package:flutter/material.dart';
import 'package:shopsmart_users_en/admin/SalesAnalyticsScreen.dart';
import '../Donation/donate_food.dart';
import '../Donation/donate_money.dart';
import '../Donation/donation_screen.dart';
import '../screens/inner_screens/orders/free/orders_screen.dart';
import '../admin/search_screen_admin.dart';

import '../admin/edit_upload_product_form.dart';
import '../services/assets_manager.dart';

class DashboardButtonsModel {
  final String text, imagePath;
  final Function onPressed;

  DashboardButtonsModel({
    required this.text,
    required this.imagePath,
    required this.onPressed,
  });

  static List<DashboardButtonsModel> dashboardBtnList(context) => [
        DashboardButtonsModel(
          text: "Add a new product",
          imagePath: AssetsManager.cloud,
          onPressed: () {
            Navigator.pushNamed(context, EditOrUploadProductScreen.routeName);
          },
        ),
        DashboardButtonsModel(
          text: "Inspect all products",
          imagePath: AssetsManager.emptySearch,
          onPressed: () {
            Navigator.pushNamed(context, SearchScreenAdmin.routeName);
          },
        ),
        DashboardButtonsModel(
          text: "Sales Analytic",
          imagePath: AssetsManager.order,
          onPressed: () {
            Navigator.pushNamed(context, SalesAnalyticsScreen.routeName);
          },
        ),
        // DashboardButtonsModel(
        //   text: "Donation",
        //   imagePath: AssetsManager.donation,
        //   onPressed: () {
        //     Navigator.pushNamed(context, DonationScreen.routeName);
        //   },
        // ),
        // DashboardButtonsModel(
        //   text: "Food Donation",
        //   imagePath: AssetsManager.fooddonation,
        //   onPressed: () {
        //     Navigator.pushNamed(context, DonateFood.routeName);
        //   },
        // ),
        // DashboardButtonsModel(
        //   text: "Money Donation",
        //   imagePath: AssetsManager.moneydonation,
        //   onPressed: () {
        //     Navigator.pushNamed(context, DonateMoney.routeName);
        //   },
        // ),
      ];
}
