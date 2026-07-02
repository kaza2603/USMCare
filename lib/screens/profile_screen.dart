import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:provider/provider.dart';
import '../admin/edit_upload_product_form.dart';
import '../loading_manager.dart';
import '../models/users_model.dart';
import '../providers/theme_provider.dart';
import '../providers/user_provider.dart';
import '../services/assets_manager.dart';
import '../services/global_method.dart';
import '../subscription/SubscriptionScreen.dart';
import '../widgets/app_name_text.dart';
import '../widgets/texts/subtitle_text.dart';
import '../widgets/texts/title_text.dart';
import 'auth/EditProfileScreen.dart';
import 'auth/login_page.dart';
import 'inner_screens/address_screen.dart';
import 'inner_screens/orders/free/orders_screen.dart';
import 'inner_screens/orders/premium/orders_screen_premium.dart';
import 'inner_screens/viewed_recently.dart';
import 'inner_screens/wishlist.dart';
import 'package:shopsmart_users_en/screens/chatbot_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    fetchUserInfoLocal();
    super.initState();
  }

  bool _isLoading = true;
  UserModel? userModel;
  Future<void> fetchUserInfoLocal() async {
    if (user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    try {
      userModel = await userProvider.fetchUserInfo();
    } catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    //Notice the super-call here.
    super.build(context);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          title: const AppNameTextWidget(
            fontSize: 18,
          ),
          leading: Padding(
            padding: const EdgeInsets.only(left: 15, top: 5, bottom: 5),
            child: Image.asset(
              AssetsManager.logoUsmCare,
            ),
          ),
        ),
        body: LoadingManager(
          isLoading: _isLoading,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 5,
                ),
                Visibility(
                  visible: userModel == null,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: TitlesTextWidget(
                      label: "Login to save your details, and access your info",
                      maxLines: 3,
                    ),
                  ),
                ),
                Visibility(
                  visible: userModel != null,
                  child: const SizedBox(
                    height: 20,
                  ),
                ),
                userModel == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                  width: 3,
                                ),
                              ),
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(context).cardColor,
                                  border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .background,
                                    width: 3,
                                  ),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      userModel!.userImage,
                                    ),
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 20,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TitlesTextWidget(
                                  label: userModel!.userName,
                                ),
                                SubtitlesTextWidget(
                                  label: userModel!.userEmail,
                                ),
                              ],
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                // Navigate using the named route
                                Navigator.pushNamed(
                                    context, EditProfileScreen.routeName);
                              },
                              child: Icon(
                                Icons.edit,
                                size: 24,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TitlesTextWidget(
                        label: 'General',
                        fontSize: 14,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      user == null
                          ? Center(
                              child: SubtitlesTextWidget(
                                  label: "Please Login to see your details"),
                            )
                          : Column(
                              children: [
                                CustomListTile(
                                  text: 'All Order',
                                  imagePath: AssetsManager.orderSvg,
                                  function: () async {
                                    await GlobalMethods.showOrdersDialog(
                                      mounted: mounted,
                                      context: context,
                                      basicCourseOrders: () async {
                                        await Navigator.pushNamed(context,
                                            OrdersScreenFree.routeName);
                                      },
                                      premiumCourseOrders: () async {
                                        await Navigator.pushNamed(context,
                                            OrdersScreenPremium.routeName);
                                      },
                                    );
                                  },
                                ),
                                CustomListTile(
                                  text: 'Wishlist',
                                  imagePath: AssetsManager.wishlistSvg,
                                  function: () async {
                                    await Navigator.pushNamed(
                                        context, WishlistScreen.routeName);
                                  },
                                ),
                                CustomListTile(
                                  text: 'Address',
                                  imagePath: AssetsManager.address,
                                  function: () async {
                                    await Navigator.pushNamed(
                                        context, AddressScreen.routeName);
                                  },
                                ),
                                CustomListTile(
                                  text: 'Viewed recently',
                                  imagePath: AssetsManager.recent,
                                  function: () async {
                                    await Navigator.pushNamed(
                                        context, ViewedRecScreen.routeName);
                                  },
                                ),
                                CustomListTile(
                                  text: 'Subscription',
                                  imagePath: AssetsManager
                                      .ai, // Add a relevant SVG/icon
                                  function: () async {
                                    await Navigator.pushNamed(
                                        context, SubscriptionScreen.routeName);
                                  },
                                ),
                              ],
                            ),
                      const Divider(),
                      const SizedBox(
                        height: 10,
                      ),
                      const TitlesTextWidget(
                        label: 'Settings',
                        fontSize: 14,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: themeProvider.getIsDarkTheme,
                          onChanged: (value) {
                            themeProvider.setDarkTheme(value);
                          },
                          visualDensity: VisualDensity.compact,
                          title: SubtitlesTextWidget(
                            label: themeProvider.getIsDarkTheme
                                ? 'Dark mode'
                                : 'Light mode',
                            fontSize: 14,
                          ),
                          secondary: Image.asset(
                            AssetsManager.theme,
                            height: 32,
                          ),
                        ),
                      ),
                      const Divider(),
                      const SizedBox(
                        height: 10,
                      ),
                      // const TitlesTextWidget(
                      //   label: 'Others',
                      //   fontSize: 14,
                      // ),
                      // const SizedBox(
                      //   height: 15,
                      // ),
                      // CustomListTile(
                      //   text: 'USMCare Chatbot',
                      //   imagePath: AssetsManager.ai,
                      //   function: () async {
                      //     await Navigator.pushNamed(
                      //         context, ChatbotScreen.routeName);
                      //   },
                      // ),
                      // const SizedBox(
                      //   height: 15,
                      // ),
                      // CustomListTile(
                      //   text: 'Donation',
                      //   imagePath: AssetsManager.donation,
                      //   function: () async {
                      //     await Navigator.pushNamed(
                      //         context, DonationScreen.routeName);
                      //   },
                      // ),
                      const SizedBox(
                        height: 20,
                      ),
                      Center(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  user == null ? Colors.blue : Colors.red),
                          onPressed: () async {
                            await onAuthAction();
                          },
                          icon: Icon(
                            user == null ? Icons.login : Icons.logout,
                            color: Colors.white,
                            size: 20,
                          ),
                          label: Text(
                            user == null ? "Login" : 'Logout',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> onAuthAction() async {
    if (user == null) {
      Navigator.of(context).pushNamed(LoginScreen.routeName);
      return;
    } else {
      GlobalMethods.warningOrErrorDialog(
        subtitle: "Confirm Logout",
        fct: () async {
          await FirebaseAuth.instance.signOut();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ),
              (Route<dynamic> route) => false,
            );
          });
        },
        context: context,
        isError: false,
      );
    }
  }
}

class CustomListTile extends StatelessWidget {
  const CustomListTile(
      {super.key,
      required this.imagePath,
      required this.text,
      required this.function});

  final String imagePath, text;
  final VoidCallback function;
  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      onTap: function,
      leading: Image.asset(
        imagePath,
        height: 32,
      ),
      title: SubtitlesTextWidget(
        label: text,
        fontSize: 14,
      ),
      trailing: const Icon(
        IconlyLight.arrowRight2,
        size: 14,
      ),
    );
  }
}
