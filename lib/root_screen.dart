import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:provider/provider.dart';
import 'package:shopsmart_users_en/services/assets_manager.dart';
import 'package:shopsmart_users_en/consts/app_color.dart';
import 'Donation/donation_screen.dart';
import 'loading_manager.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider_premium.dart';
import 'providers/products_provider.dart';
import 'providers/user_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/cart/cart_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/profile_screen.dart';

class RootScreen extends StatefulWidget {
  static const routeName = '/RootScreen';
  const RootScreen({Key? key}) : super(key: key);

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  late PageController _pageController;
  bool isLoadingProds = true;
  String displayError = "";
  bool hasError = false;

  @override
  void initState() {
    super.initState();

    _pageController = PageController(initialPage: currentScreen);
  }

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isLoadingProds) {
      fetchFCT();
    }
  }

  Future<void> fetchFCT() async {
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final productsProvider =
        Provider.of<ProductsProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    // needed to understand if the user has rate a product of not.
    final ordersProvider =
        Provider.of<OrdersProviderPremium>(context, listen: false);
    try {
      Future.wait({
        productsProvider.fetchProducts(category: null),
        userProvider.fetchUserInfo(),
      });
      // To fetch the wishlist also to to display it and know which are in the user wish
      Future.wait({
        wishlistProvider.fetchWishlist(),
        cartProvider.fetchCart(),
        ordersProvider.fetchOrders(),
      });
    } catch (error) {
      log("error in fetching cart $error");
      setState(() {
        displayError = error.toString();
        hasError = true;
      });

      // log("hasError $hasError");
      log("displayError $displayError");
    } finally {
      setState(() {
        isLoadingProds = false;
      });
    }
  }

  int currentScreen = 0;
  List<Widget> screens = const [
    HomeScreen(),
    SearchScreen(),
    CartScreen(),
    DonationScreen(),
    ChatbotScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    return LoadingManager(
      isLoading: isLoadingProds,
      child: Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        // floatingActionButton: FloatingActionButton(
        //   mini: true,
        //   // materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        //   hoverElevation: 10,
        //   tooltip: 'Search',
        //   elevation: 0,
        //   child: const Icon(Icons.add),
        //   onPressed: () {},
        // ),
        // appBar: PreferredSize(
        //   preferredSize:
        //       Size.fromHeight(30), // Increase the height to add space
        //   child: AppBar(
        //     backgroundColor: Colors.white,
        //     flexibleSpace: Center(
        //       child: Padding(
        //         padding: const EdgeInsets.all(3.0),
        //         child: SizedBox(
        //           width: 400, // Set your desired width
        //           height: 400, // Set your desired height
        //           child: Image.asset(
        //             AssetsManager.logoUsm,
        //             fit: BoxFit.contain,
        //           ),
        //         ),
        //       ),
        //     ),
        //   ),
        // ),

        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: screens, // screens[currentScreen],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentScreen,
          backgroundColor: AppColor.darkPrimary,
          elevation: 10,
          height: kBottomNavigationBarHeight,
          onDestinationSelected: (index) {
            setState(() {
              currentScreen = index;
            });
            _pageController.jumpToPage(currentScreen);
          },
          destinations: [
            const NavigationDestination(
              selectedIcon: Icon(Icons.home, color: AppColor.orangeColor),
              icon: Icon(IconlyLight.home, color: AppColor.greyColor),
              label: "Home",
            ),
            const NavigationDestination(
              selectedIcon:
                  Icon(IconlyBold.search, color: AppColor.orangeColor),
              icon: Icon(IconlyLight.search, color: AppColor.greyColor),
              label: "Search",
            ),
            NavigationDestination(
              selectedIcon:
                  const Icon(IconlyBold.bag2, color: AppColor.orangeColor),
              icon: Badge(
                backgroundColor: Colors.orangeAccent,
                textColor: Colors.white,
                label: Text(cartProvider.getCartItems.length.toString()),
                child: const Icon(IconlyLight.bag2, color: AppColor.greyColor),
              ),
              label: "Cart",
            ),
            const NavigationDestination(
              selectedIcon:
                  Icon(Icons.volunteer_activism, color: AppColor.orangeColor),
              icon: Icon(Icons.volunteer_activism_outlined,
                  color: AppColor.greyColor),
              label: "Donation", // Add this new destination
            ),
            const NavigationDestination(
              selectedIcon: Icon(Icons.chat, color: AppColor.orangeColor),
              icon: Icon(Icons.chat_outlined, color: AppColor.greyColor),
              label: "Chatbot", // Add this new destination
            ),
            const NavigationDestination(
              selectedIcon:
                  Icon(IconlyBold.profile, color: AppColor.orangeColor),
              icon: Icon(IconlyLight.profile, color: AppColor.greyColor),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
