import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.loaderSize = 40});
  final double loaderSize;
  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator()
        // LoadingAnimationWidget.dotsTriangle(
        //   color: Colors.blue,
        //   // leftDotColor: const Color(0xFF1A1A3F),
        //   // rightDotColor: const Color(0xFFEA3799),
        //   size: loaderSize,
        // ),
        );
  }
}
