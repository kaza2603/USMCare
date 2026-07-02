import 'package:flutter/material.dart';

import '../../../models/products_model.dart';
import '../../../models/rating_model.dart';
import '../../texts/subtitle_text.dart';
import '../../texts/title_text.dart';

class ReviewChart extends StatelessWidget {
  const ReviewChart({
    Key? key,
    required this.product,
    required this.ratings,
  }) // required this.product, required this.ratings
  : super(key: key);
  final ProductModel product;
  final List<Rating> ratings;
  @override
  Widget build(BuildContext context) {
    // log("percentLength(5) ${percentLength(5)}");
    // log("ratings ${product.numberOfRatings!}");
    // log(" (percentLength(5) ~/ product.numberOfRatings!) ${(percentLength(5) ~/ product.numberOfRatings!)}");
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
              border: Border.all(width: 0.4),
            ),
            child: Padding(
              padding: const EdgeInsets.all(28.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 8),
                        TitlesTextWidget(
                          label: product.averageRating.toString(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    child: SubtitlesTextWidget(
                      label:
                          "Total Ratings (${ratings.length})", //${ratings.length}
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: FittedBox(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                chartRow(
                  context,
                  '5',
                  ((percentLength(5) / product.numberOfRatings!) * 100).toInt(),
                ),
                chartRow(
                  context,
                  '4',
                  ((percentLength(4) / product.numberOfRatings!) * 100).toInt(),
                ),
                chartRow(
                  context,
                  '3',
                  ((percentLength(3) / product.numberOfRatings!) * 100).toInt(),
                ),
                chartRow(
                  context,
                  '2',
                  ((percentLength(2) / product.numberOfRatings!) * 100).toInt(),
                ),
                chartRow(
                  context,
                  '1',
                  ((percentLength(1) / product.numberOfRatings!) * 100).toInt(),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget chartRow(BuildContext context, String label, int pct) {
    return Row(
      children: [
        SubtitlesTextWidget(label: label),
        const SizedBox(width: 8),
        const Icon(Icons.star, color: Colors.amber),
        Padding(
          padding: const EdgeInsetsDirectional.all(6),
          child: Stack(
            children: [
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text(''),
              ),
              Container(
                width: MediaQuery.of(context).size.width * (pct / 100) * 0.7,
                decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text(''),
              ),
            ],
          ),
        ),
        SubtitlesTextWidget(label: '$pct%'),
      ],
    );
  }

//  Check how many rating equal to ratingNumber,
// For example get the total number of rating 5
  int percentLength(int ratingNumber) {
    return ratings
        .where(
          (element) => element.ratingValue == ratingNumber,
        )
        .length;
  }
}
