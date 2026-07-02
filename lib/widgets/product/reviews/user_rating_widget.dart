import 'package:flutter/material.dart';

import '../../../models/rating_model.dart';
import '../../texts/subtitle_text.dart';
import '../../texts/title_text.dart';
import 'ratings.dart';

class UsersRating extends StatelessWidget {
  const UsersRating({super.key, required this.rating});
  final Rating rating;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            leading: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(
                rating.userImage,
              ),
            ),
            title: TitlesTextWidget(
              label: rating.userName,
              fontSize: 16,
            ),
            subtitle: RatingStars(
              rating: rating.ratingValue.toDouble(),
              mainAxisAlignment: MainAxisAlignment.start,
              starSize: 18,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert_outlined),
              onPressed: () {},
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: SubtitlesTextWidget(
              label: rating.comment,
              fontSize: 14,
            ),
          )
        ],
      ),
    );
  }
}
