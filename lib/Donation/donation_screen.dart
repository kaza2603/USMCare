import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:shopsmart_users_en/Donation/food.dart';
import 'package:shopsmart_users_en/Donation/money.dart';
import 'package:shopsmart_users_en/consts/constants.dart';
import 'package:shopsmart_users_en/screens/profile_screen.dart';
import '../../services/assets_manager.dart';
// import '../profile/profile_screen.dart'; // Import the ProfileScreen
import '../widgets/texts/title_text.dart';

class DonationScreen extends StatelessWidget {
  static const routeName = '/donationScreen';

  const DonationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(label: "Donation Page"),
      ),
      body: Stack(
        children: [
          // Scrollable content
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(
                  height: 15,
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.25,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Swiper(
                      autoplay: true,
                      itemBuilder: (BuildContext context, int index) {
                        return Image.asset(
                          Constants.bannersDonationImages[index],
                          fit: BoxFit.fill,
                        );
                      },
                      itemCount: Constants.bannersDonationImages.length,
                      pagination: const SwiperPagination(
                        builder: DotSwiperPaginationBuilder(
                          activeColor: Colors.red,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),

          // Centered icons with text
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.monetization_on_rounded,
                        size: 100,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const MoneyDonationScreen(),
                          ),
                        );
                        debugPrint("money icon pressed");
                      },
                    ),
                    const Text(
                      "Donate Money",
                      style: TextStyle(fontSize: 16, color: Colors.red),
                    ),
                  ],
                ),
                const SizedBox(width: 50),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.food_bank,
                        size: 100,
                        color: Colors.blue,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FoodDonationScreen(),
                          ),
                        );
                        debugPrint("food icon pressed");
                      },
                    ),
                    const Text(
                      "Donate Food",
                      style: TextStyle(fontSize: 16, color: Colors.blue),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Positioned image at the bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 200,
              child: Image.asset(
                AssetsManager.donationImages7,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
