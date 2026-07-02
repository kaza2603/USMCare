import 'package:dynamic_color/dynamic_color.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'consts/app_color.dart';
import 'consts/constants.dart';
import 'consts/theme_data.dart';
import 'providers/address_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/orders_provider_free.dart';
import 'providers/orders_provider_premium.dart';
import 'providers/products_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/user_provider.dart';
import 'providers/viewed_prod_provider.dart';
import 'providers/wishlist_provider.dart';
import 'root_screen.dart';
import 'routes.dart';
import 'widgets/error_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    // DeviceOrientation.landscapeLeft,
    // DeviceOrientation.landscapeRight,
  ]).then((_) async {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MyAppMainScreen();
  }
}

class MyAppMainScreen extends StatefulWidget {
  const MyAppMainScreen({Key? key}) : super(key: key);

  @override
  State<MyAppMainScreen> createState() => _MyAppMainScreenState();
}

class _MyAppMainScreenState extends State<MyAppMainScreen> {
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = initFirebase();
  }

  Future<void> initFirebase() async {
    await Firebase.initializeApp();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) {
            //Notify about theme changes
            return ThemeProvider();
          }),
          ChangeNotifierProvider(create: (_) {
            return ProductsProvider();
          }),
          ChangeNotifierProvider(create: (_) {
            return WishlistProvider();
          }),
          ChangeNotifierProvider(
            create: (_) => CartProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => ViewedProdProvider(),
          ),
          ChangeNotifierProvider(
            create: (_) => UserProvider(),
          ),
          ChangeNotifierProvider(create: (_) {
            return AddressProvider();
          }),
          ChangeNotifierProvider(create: (_) {
            return OrdersProviderPremium();
          }),
          ChangeNotifierProvider(create: (_) {
            return OrdersProviderFree();
          }),
        ],
        child: Consumer<ThemeProvider>(
            builder: (context, themeChangeProvider, ch) {
          return FutureBuilder(
            future: _initFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator.adaptive(),
                  ),
                );
              } else if (snapshot.hasError) {
                return Scaffold(
                  body: Center(
                    child: MyErrorWidget(
                        errorMessage:
                            "Something went wrong: ${snapshot.error}"),
                  ),
                );
              }
              return DynamicColorBuilder(builder:
                  (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
                ColorScheme lightColorScheme;
                ColorScheme darkColorScheme;

                if (lightDynamic != null && darkDynamic != null) {
                  lightColorScheme = lightDynamic.harmonized()..copyWith();
                  lightColorScheme =
                      lightColorScheme.copyWith(primary: AppColor.lightPrimary);
                  darkColorScheme = darkDynamic.harmonized()..copyWith();
                  darkColorScheme =
                      darkColorScheme.copyWith(primary: AppColor.darkPrimary);
                } else {
                  lightColorScheme =
                      ColorScheme.fromSeed(seedColor: AppColor.lightPrimary);
                  darkColorScheme = ColorScheme.fromSeed(
                    seedColor: const Color.fromARGB(255, 255, 159, 250),
                    brightness: Brightness.dark,
                  );
                }
                return MaterialApp(
                  debugShowCheckedModeBanner: false,
                  title: Constants.appName, // 'Spring boot & Flutter',
                  theme: Styles.themeData(
                      isDarkTheme: themeChangeProvider.getIsDarkTheme,
                      context: context,
                      colorScheme: themeChangeProvider.getIsDarkTheme
                          ? darkColorScheme
                          : lightColorScheme),
                  home: const RootScreen(), //const LoginPage(),
                  routes: appRoutes,
                );
              });
            },
          );
        }),
      ),
    );
  }
}
