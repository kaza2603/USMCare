import 'package:flutter/material.dart';
import 'package:shopsmart_users_en/admin_screen.dart';
import 'package:shopsmart_users_en/screens/auth/EditProfileScreen.dart';
import 'package:shopsmart_users_en/screens/cart/MFAScreenCart.dart';
import 'Donation/donate_food.dart';
import 'Donation/donate_money.dart';
import 'admin/SalesAnalyticsScreen.dart';
import 'admin/admin_register_screen.dart';
import 'admin/edit_upload_product_form.dart';
import 'admin/search_screen_admin.dart';
import 'root_screen.dart';
import 'screens/auth/MFAScreen.dart';
import 'screens/auth/forgot_password.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/register.dart';
import 'screens/inner_screens/address_form.dart';
import 'screens/inner_screens/address_screen.dart';
import 'screens/inner_screens/checkout_screen.dart';
import 'screens/inner_screens/orders/free/orders_screen.dart';
import 'screens/inner_screens/orders/premium/orders_screen_premium.dart';
import 'screens/inner_screens/product_details.dart';
import 'screens/inner_screens/viewed_recently.dart';
import 'screens/inner_screens/wishlist.dart';
import 'screens/search_screen.dart';
import 'screens/chatbot_screen.dart';
import 'Donation/donation_screen.dart';
import 'admin_screen.dart';
import 'subscription/SubscriptionScreen.dart';

Map<String, WidgetBuilder> get appRoutes {
  return {
    RootScreen.routeName: (ctx) => const RootScreen(),
    RegisterScreen.routeName: (ctx) => const RegisterScreen(),
    LoginScreen.routeName: (ctx) => const LoginScreen(),
    ForgotPasswordScreen.routeName: (ctx) => const ForgotPasswordScreen(),
    BillingAddressScreen.routeName: (ctx) => const BillingAddressScreen(),
    AddressScreen.routeName: (ctx) => const AddressScreen(),
    CheckoutScreen.routeName: (ctx) => const CheckoutScreen(),
    ProductDetails.routeName: (ctx) => const ProductDetails(),
    SearchScreen.routeName: (ctx) => const SearchScreen(),
    WishlistScreen.routeName: (ctx) => const WishlistScreen(),
    ViewedRecScreen.routeName: (ctx) => const ViewedRecScreen(),
    OrdersScreenFree.routeName: (ctx) => const OrdersScreenFree(),
    OrdersScreenPremium.routeName: (ctx) => const OrdersScreenPremium(),
    ChatbotScreen.routeName: (ctx) =>
        const ChatbotScreen(), // Add ChatbotScreen route
    DonationScreen.routeName: (context) => const DonationScreen(),
    DonateFood.routeName: (context) => const DonateFood(),
    DonateMoney.routeName: (context) => const DonateMoney(),
    AdminRegisterScreen.routeName: (ctx) => const AdminRegisterScreen(),
    DashboardScreen.routeName: (context) => const DashboardScreen(),
    EditOrUploadProductScreen.routeName: (context) =>
        const EditOrUploadProductScreen(),
    SearchScreenAdmin.routeName: (context) => const SearchScreenAdmin(),
    EditProfileScreen.routeName: (context) => const EditProfileScreen(),
    SubscriptionScreen.routeName: (context) => const SubscriptionScreen(),
    SalesAnalyticsScreen.routeName: (context) => const SalesAnalyticsScreen(),
    MFAScreen.routeName: (context) => const MFAScreen(),
    MFAScreenCart.routeName: (context) => const MFAScreenCart(),
  };
}
