import 'package:flutter/material.dart';
import '../services/utils.dart';
import 'texts/subtitle_text.dart';
import 'texts/title_text.dart';
import 'custom_elevated_button.dart';

class EmptyBagWidget extends StatelessWidget {
  const EmptyBagWidget(
      {Key? key,
      required this.imagePath,
      required this.title,
      required this.subtitle,
      required this.buttonText})
      : super(key: key);
  final String imagePath;
  final String title;
  final String subtitle;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    Size size = Utils(context).getScreenSize;
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.only(top: 50),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Image.asset(
                  imagePath,
                  width: double.infinity,
                  height: size.height * 0.35,
                ),
                const SizedBox(
                  height: 10,
                ),
                const Text(
                  'Whoops!',
                  style: TextStyle(
                      color: Colors.red,
                      fontSize: 40,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(
                  height: 20,
                ),
                TitlesTextWidget(label: title, fontSize: 20),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SubtitlesTextWidget(
                    label: subtitle,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 40),
                CustomElevatedButton(
                  buttonText: buttonText,
                  horizontalPadding: 0,
                  verticalPadding: 0,
                  elevation: 0,
                  fct: () {},
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
