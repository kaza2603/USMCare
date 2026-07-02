import 'package:flutter/material.dart';
import 'services/assets_manager.dart';

class LoadingManager extends StatelessWidget {
  const LoadingManager({Key? key, required this.isLoading, required this.child})
      : super(key: key);
  final bool isLoading;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading) ...[
          Container(
            color: Colors.black.withOpacity(0.7),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  AssetsManager.dogecoin,
                  height: 100,
                  width: 100,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Material(
                        child: Text(
                      "Loading ...",
                      style: TextStyle(fontStyle: FontStyle.italic),
                    )),
                    // LoadingWidget(),
                  ],
                ),
              ],
            ),
          )
        ]
      ],
    );
  }
}
