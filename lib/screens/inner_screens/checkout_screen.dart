import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../consts/my_icons.dart';
import '../../loading_manager.dart';
import '../../models/payment_method.dart';
import '../../providers/address_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider_free.dart';
import '../../providers/products_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/assets_manager.dart';
import '../../services/global_method.dart';
import '../../services/utils.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import '../../widgets/go_back_widget.dart';
import '../../widgets/payment_method_widget.dart';
import '../cart/bottom_checkout.dart';
import 'address_screen.dart';
import 'orders/order_summary.dart';
import 'successful_screen.dart';

class CheckoutScreen extends StatefulWidget {
  static const routeName = '/CheckoutScreen';
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String chosenPaymentMethod = paymentsMehtodsList[0].title;
  int chosenShippingMethod = 0;
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final productsProvider = Provider.of<ProductsProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return LoadingManager(
      isLoading: isLoading,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: const TitlesTextWidget(
            label: "Checkout screen",
          ),
          centerTitle: false,
          leading: const GoBackWidget(),
        ),
        bottomSheet: CartBottomSheetWidget(
          buttonText: 'Purchase',
          amount: cartProvider.getTotal(productsProvider: productsProvider),
          function: () async {
            await placeOrderPremium(
              cartProvider: cartProvider,
              addressProvider: addressProvider,
              productsProvider: productsProvider,
              userProvider: userProvider,
            );
            // await placeOrderFree(
            //   cartProvider: cartProvider,
            //   addressProvider: addressProvider,
            //   productsProvider: productsProvider,
            //   userProvider: userProvider,
            // );

            // await GlobalMethods.showOrdersDialog(
            //   context: context,
            //   basicCourseOrders: () async {
            //     await placeOrderFree(
            //       cartProvider: cartProvider,
            //       productsProvider: productsProvider,
            //     );
            //   },
            //   premiumCourseOrders: () async {
            //     await placeOrderPremium(
            //       cartProvider: cartProvider,
            //       addressProvider: addressProvider,
            //       productsProvider: productsProvider,
            //       userProvider: userProvider,
            //     );
            //   },
            //   mounted: mounted,
            // );
          },
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
            child: Column(
              // mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 15,
                ),
                /////Delivery Address
                addressProvider.getChosenAddress == null
                    ? Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(14.0),
                              ),
                              onPressed: () async {
                                Navigator.pushNamed(
                                  context,
                                  AddressScreen.routeName,
                                );
                              },
                              icon: const Icon(Icons.map_rounded),
                              label: const Text(
                                'Select your address first',
                              ),
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          Row(
                            children: [
                              const TitlesTextWidget(
                                label: 'Delivery Address',
                                fontSize: 16,
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(
                                      context, AddressScreen.routeName);
                                },
                                child: const SubtitlesTextWidget(
                                  label: "Change",
                                  fontSize: 14,
                                  textDecoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          Row(
                            children: [
                              Image.asset(
                                AssetsManager.mapRounded,
                                height: 60,
                              ),
                              const SizedBox(
                                width: 12,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SubtitlesTextWidget(
                                    label: addressProvider
                                        .getChosenAddress!.addressTitle,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  SubtitlesTextWidget(
                                    label: addressProvider
                                        .getChosenAddress!.streetName,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Icon(
                                AppIcons.chevron_right,
                                color: Utils(context).color,
                              )
                            ],
                          ),
                        ],
                      ),

                const SizedBox(
                  height: 20,
                ),
                //////payment method/////
                const TitlesTextWidget(
                  label: 'Payment Method',
                  fontSize: 16,
                ),
                const SizedBox(
                  height: 14,
                ),
                ListView.builder(
                  itemCount: paymentsMehtodsList.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (ctx, index) {
                    return Padding(
                      padding: const EdgeInsets.all(5.0),
                      child: PaymentMethodCart(
                        title: paymentsMehtodsList[index].title,
                        leadingIcon: paymentsMehtodsList[index].iconData,
                        function: () {
                          setState(() {
                            chosenPaymentMethod =
                                paymentsMehtodsList[index].title;
                          });
                        },
                        isChosen: chosenPaymentMethod ==
                            paymentsMehtodsList[index].title,
                      ),
                    );
                  },
                ),
                const SizedBox(
                  height: 14,
                ),

                const SizedBox(
                  height: 16,
                ),

                //////order Summary//////
                OrderSummaryWidget(
                  subtotal: cartProvider
                      .getTotal(productsProvider: productsProvider)
                      .toString(),
                ),

                const SizedBox(
                  height: 20,
                ),

                const SizedBox(
                  height: kBottomNavigationBarHeight + 10,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> placeOrderFree({
    required CartProvider cartProvider,
    required ProductsProvider productsProvider,
    //  no need for basic course
    required AddressProvider addressProvider,
    required UserProvider userProvider,
  }) async {
    final ordersProvider =
        Provider.of<OrdersProviderFree>(context, listen: false);

    final auth = FirebaseAuth.instance;
    User? user = auth.currentUser;
    final uid = user!.uid;
    cartProvider.getCartItems.forEach((key, value) async {
      final getCurrProduct = productsProvider.findByProdId(value.productId);

      final orderId = const Uuid().v4();
      try {
        setState(() {
          isLoading = true;
        });
        if (userProvider.getUserModel == null) {
          GlobalMethods.warningOrErrorDialog(
            subtitle: "No user found",
            context: context,
            isError: true,
            fct: () {},
          );
          return;
        }
        await FirebaseFirestore.instance
            .collection('ordersFree')
            .doc(orderId)
            .set({
          'orderId': orderId,
          'userId': uid,
          'productId': value.productId,
          "productTitle": getCurrProduct!.productTitle,
          'price': getCurrProduct.productPrice * value.quantity,
          'totalPrice':
              cartProvider.getTotal(productsProvider: productsProvider),
          'quantity': value.quantity,
          'imageUrl': getCurrProduct.productImage,
          'userName': user.displayName,
          'orderDate': Timestamp.now(),
        });

        await cartProvider.clearCartFromFirebase();
        cartProvider.clearLocalCart();
        await ordersProvider.fetchOrders();
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SuccessfullScreen(
              title: "Payment Success!",
              subtitle:
                  'Your order place successfully and forward to the seller',
              imagePath: AssetsManager.successful,
            ),
            fullscreenDialog: true,
          ),
        );
      } on FirebaseException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message.toString(),
          context: context,
          isError: true,
          fct: () {},
        );
      } catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.toString(),
          context: context,
          isError: true,
          fct: () {},
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    });
  }

  Future<void> placeOrderPremium({
    required CartProvider cartProvider,
    required ProductsProvider productsProvider,
    required AddressProvider addressProvider,
    required UserProvider userProvider,
  }) async {
    final auth = FirebaseAuth.instance;
    User? user = auth.currentUser;
    final uid = user!.uid;
    final sharedOrderId = const Uuid().v4();
    try {
      setState(() {
        isLoading = true;
      });
      if (userProvider.getUserModel == null) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: "No user found",
          context: context,
          isError: true,
          fct: () {},
        );
        return;
      } else if (addressProvider.chosenAddress == null) {
        await GlobalMethods.warningOrErrorDialog(
          subtitle: "Select your billing address first",
          context: context,
          isError: true,
          fct: () {},
        );
        return;
      }
      final ordersRef = FirebaseFirestore.instance
          .collection('ordersPremium')
          .doc(sharedOrderId);

      await ordersRef.set({
        // Order
        'sharedOrderId': sharedOrderId,
        'orderDate': Timestamp.now(),
        'orderStatus': "in-process",
        'totalPrice': cartProvider.getTotal(productsProvider: productsProvider),
        // User
        'userId': uid,
        'firstName': addressProvider.chosenAddress!.firstName,
        'lastName': addressProvider.chosenAddress!.lastName,
        'streetName': addressProvider.chosenAddress!.streetName,
        'zipCode': addressProvider.chosenAddress!.zipCode,
        'city': addressProvider.chosenAddress!.city,
        'phoneNumber': addressProvider.chosenAddress!.phoneNumber,
      });
      // To add the order id to the user order list
      final userRef = FirebaseFirestore.instance.collection('users').doc(uid);

      userProvider.getUserModel!.ordersIds.insert(0, sharedOrderId);
      await userRef.update({
        "ordersId": userProvider.getUserModel!.ordersIds,
      });

      // To add the suborders
      cartProvider.getCartItems.forEach((key, value) async {
        final getCurrProduct = productsProvider.findByProdId(value.productId);
        String localOrderId = const Uuid().v4();
        // It was .add but like that I can put the doc id
        await ordersRef.collection('suborders').doc(localOrderId).set({
          // Order
          'sharedOrderId': sharedOrderId,
          'localOrderId': localOrderId,
          'quantity': value.quantity,
          // Product
          'productId': value.productId,
          'title': getCurrProduct!.productTitle,
          'productPrice': getCurrProduct.productPrice,
          'imageUrl': getCurrProduct.productImage,
        });
        Fluttertoast.showToast(msg: "Order has been placed");
        await cartProvider.clearCartFromFirebase();
        cartProvider.clearLocalCart();
        // await ordersProvider.fetchOrders();
      });
      await placeOrderFree(
        cartProvider: cartProvider,
        addressProvider: addressProvider,
        productsProvider: productsProvider,
        userProvider: userProvider,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => SuccessfullScreen(
            title: "Payment Success!",
            subtitle: 'Your order place successfully and forward to the seller',
            imagePath: AssetsManager.successful,
          ),
          fullscreenDialog: true,
        ),
      );
    } on FirebaseException catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.message.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    } catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }
}
