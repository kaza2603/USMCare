import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/products_model.dart';
import '../../../models/rating_model.dart';
import '../../../providers/products_provider.dart';
import '../../error_widget.dart';
import '../../loading_widget.dart';
import '../../texts/subtitle_text.dart';
import '../../texts/title_text.dart';
import 'add_review_form.dart';
import 'reviews_chart.dart';
import 'user_rating_widget.dart';

class RatingsSreen extends StatelessWidget {
  const RatingsSreen({
    super.key,
    required this.product,
    required this.hasPurshased,
  });

  final ProductModel product;
  final bool hasPurshased;

  @override
  Widget build(BuildContext context) {
    final productsProvider = Provider.of<ProductsProvider>(context);
    final auth = FirebaseAuth.instance;
    final User? user = auth.currentUser;
    // log("product.productId ${product.productId} in rating screen");
    return Column(
      children: [
        FutureBuilder<List<Rating>>(
            future: productsProvider.fetchProductRatings(product.productId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.active) {
                return const LoadingWidget();
              }
              if (snapshot.hasError) {
                return MyErrorWidget(errorMessage: snapshot.error.toString());
              } else {
                // Before adding the future builder only show this for UI
                final ratings = snapshot.data ?? [];
                return Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // if user has rated this product
                      // if user != null &&  ratings.any((rating) => rating.userId == user.uid
                      if (user != null &&
                          ratings
                              .any((rating) => rating.userId == user.uid)) ...[
                        InkWell(
                          // required to allow the user to press on his rating to edit
                          onTap: () async {
                            final userAlreadyAddedRating = ratings.firstWhere(
                              (userRate) => userRate.userId == user.uid,
                            );
                            String comment = userAlreadyAddedRating.comment;
                            double initRating =
                                userAlreadyAddedRating.ratingValue.toDouble();
                            await addReviewFCT(
                              context: context,
                              initialRating: initRating,
                              userComment: comment,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                const TitlesTextWidget(
                                  label: 'You already rated this product ',
                                  fontSize: 16,
                                ),
                                UsersRating(
                                  rating: ratings.firstWhere(
                                    (userRate) => userRate.userId == user.uid,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ]

                      // if the user purshased this product hasPurshased
                      else if (hasPurshased) ...[
                        const SizedBox(height: 8),
                        addReview(context),
                        const SizedBox(
                          height: 10,
                        ),
                      ]

                      // if the user didnt purshas this product !hasPurshased
                      else ...[
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Container(
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .background)),
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: SubtitlesTextWidget(
                                label:
                                    'Purshase this item and let us know what you thin about it',
                              ),
                            ),
                          ),
                        ),
                      ],
                      //  if rating is not empty ratings.isNotEmpty
                      //  Display the rating if not empty
                      if (ratings.isNotEmpty) ...[
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ReviewChart(
                                product: product,
                                ratings: ratings,
                              ),
                              const SizedBox(height: 10),
                              TitlesTextWidget(
                                label: 'Total Ratings (${ratings.length})',
                                fontSize: 16,
                              ),
                              const SizedBox(height: 8),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: ratings.length,
                                itemBuilder: (context, index) {
                                  return UsersRating(
                                    rating: ratings[index],
                                  );
                                },
                              ),
                            ],
                          ),
                        )
                      ]
                      // if product is not rated yet
                      else ...[
                        const SizedBox(height: 15),
                        const Center(
                          child: SubtitlesTextWidget(
                              label: "This item is not rated yet"),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                      ]
                    ],
                  ),
                );
              }
            })
      ],
    );
  }

  Future<void> addReviewFCT({
    required BuildContext context,
    double? initialRating,
    String? userComment,
  }) async {
    // if (!hasPurshased) {
    //   return;
    // }
    // log("initialRating $initialRating");
    // log("userComment $userComment");
    await showDialog(
        context: context,
        builder: (context) {
          return RatingDialog(
            productId: product.productId,
            initialRating: initialRating ?? 4,
            userComment: userComment ?? "",
          );
        });
  }

  Widget addReview(context) {
    return InkWell(
      onTap: () async {
        await addReviewFCT(context: context);
      },
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: const [
              SizedBox(height: 18),
              TitlesTextWidget(label: "Rate this item"),
              SizedBox(height: 7),
              SubtitlesTextWidget(
                label: "Tell others what you think",
                fontSize: 12,
              ),
              SizedBox(height: 17),
              RatingStars(rating: 0),
            ]),
      ),
    );
  }
}

class RatingStars extends StatelessWidget {
  final double rating;
  final double starSize;
  final Color color;
  final MainAxisAlignment mainAxisAlignment;
  const RatingStars({
    Key? key,
    required this.rating,
    this.starSize = 24,
    this.color = Colors.yellow,
    this.mainAxisAlignment = MainAxisAlignment.spaceEvenly,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final fullStars = rating.floor();
    final halfStars = (rating - fullStars > 0.5) ? 1 : 0;
    final emptyStars = 5 - fullStars - halfStars;

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      children: [
        ...List.generate(
          fullStars,
          (index) => Icon(
            Icons.star,
            size: starSize,
            color: color,
          ),
        ),
        ...List.generate(
          halfStars,
          (index) => Icon(
            Icons.star_half,
            size: starSize,
            color: color,
          ),
        ),
        ...List.generate(
          emptyStars,
          (index) => Icon(
            Icons.star_outline,
            size: starSize,
            color: color,
          ),
        ),
      ],
    );
  }
}
