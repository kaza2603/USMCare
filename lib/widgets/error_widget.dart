import 'package:flutter/material.dart';
import '../services/assets_manager.dart';
import '../services/utils.dart';
import 'texts/title_text.dart';

class MyErrorWidget extends StatelessWidget {
  const MyErrorWidget({super.key, required this.errorMessage});
  final String errorMessage;
  @override
  Widget build(BuildContext context) {
    Size size = Utils(context).getScreenSize;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          SizedBox(
            height: size.height * 0.2,
          ),
          Image.asset(
            AssetsManager.error,
            fit: BoxFit.fill,
            width: size.width * 0.6,
            height: size.width * 0.6,
          ),
          const SizedBox(
            height: 20,
          ),
          Flexible(
            child: TitlesTextWidget(
              label: errorMessage,
              fontSize: 18,
              maxLines: 4,
            ),
          )
        ],
      ),
    );
  }
}
