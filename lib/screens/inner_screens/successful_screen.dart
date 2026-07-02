import 'package:flutter/material.dart';

import '../../root_screen.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import '../../widgets/go_back_widget.dart';

class SuccessfullScreen extends StatelessWidget {
  const SuccessfullScreen(
      {Key? key,
      required this.title,
      required this.subtitle,
      required this.imagePath})
      : super(key: key);

  final String title, subtitle, imagePath;

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Payment Successful"),
          leading: const GoBackWidget(), // Add the GoBackWidget here
          automaticallyImplyLeading: false, // Ensure no default back button
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 150),
                  Image.asset(
                    imagePath,
                    height: 120,
                    width: 120,
                  ),
                  TitlesTextWidget(
                    label: title,
                    fontSize: 24,
                  ),
                  const SizedBox(height: 16),
                  SubtitlesTextWidget(
                    label: subtitle,
                    fontSize: 14,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RootScreen.routeName);
                    },
                    child: const Text('OK'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
