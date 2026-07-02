import 'dart:developer';

import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../consts/constants.dart';
import '../models/categories_model.dart';
import '../providers/products_provider.dart';
import '../services/assets_manager.dart';
import '../services/notifications.dart';
import '../services/screen_size.dart';
import '../widgets/texts/title_text.dart';
import '../widgets/app_name_text.dart';
import '../widgets/product/ctg_rounded_widget.dart';
import '../widgets/product/latest_arrival.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    //Notice the super-call here.
    super.build(context);

    final productsProvider = Provider.of<ProductsProvider>(context);
    Size size = ScreenSize.getScreenSize(context);
    return Scaffold(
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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SingleChildScrollView(
          // physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 18,
              ),
              InkWell(
                onTap: () async {
                  try {
                    await Notifications.sendPushMessage(
                      "dvZJNYkpQZC0m97Y-PvZha:APA91bFmMWN4_UxRoEgI3T3fqz211y8Pwv5icqc_yogtsDi4PTv_QE90H2iEdIDD0szi41AcHcGg6618GpP-wlrk3Gyev4P_ll7ghp2hL-6tNUOQfz_pmOf6kLhg03kifUnjQjWfPD6S",
                      "test",
                      "title test",
                    );
                  } catch (error) {
                    log("error $error");
                  }
                },
                child: SizedBox(
                  height: size.height * 0.24,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12.0),
                      topRight: Radius.circular(12.0),
                    ),
                    child: Swiper(
                      itemBuilder: (BuildContext context, int index) {
                        return Image.asset(
                          Constants.bannersImages[index],
                          fit: BoxFit.fill,
                        );
                      },
                      autoplay: true,
                      itemCount: Constants.bannersImages.length,
                      pagination: const SwiperPagination(
                          alignment: Alignment.bottomCenter,
                          builder: DotSwiperPaginationBuilder(
                              color: Colors.white, activeColor: Colors.red)),
                      // control: const SwiperControl(color: Colors.black),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 18,
              ),
              productsProvider.getProducts.isEmpty
                  ? const SizedBox.shrink()
                  : Material(
                      color: Theme.of(context).cardColor,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const TitlesTextWidget(
                              label: "Latest arrival",
                              fontSize: 22,
                            ),
                            const SizedBox(
                              height: 18,
                            ),
                            SizedBox(
                              height: size.height * 0.2,
                              child: ListView.builder(
                                  itemCount:
                                      productsProvider.getProducts.length > 7
                                          ? 7
                                          : productsProvider.getProducts.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (ctx, index) {
                                    return ChangeNotifierProvider.value(
                                      value:
                                          productsProvider.getProducts[index],
                                      child:
                                          const LatestArrivalProductsWidget(),
                                    );
                                  }),
                            ),
                          ],
                        ),
                      ),
                    ),

              const SizedBox(
                height: 18,
              ),
              //popular category title
              const TitlesTextWidget(
                label: "Categories",
                fontSize: 22,
              ),

              const SizedBox(
                height: 14,
              ),
              ////popular category list
              Center(
                child: Wrap(
                  // spacing: 8.0,
                  // runSpacing: 4.0,
                  children: List.generate(
                    categoriesList.length,
                    (index) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CategoryRoundedWidget(
                        image: categoriesList[index].image,
                        name: categoriesList[index].name,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                height: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
