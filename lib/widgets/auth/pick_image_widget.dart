import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../rounded_icon_btn.dart';

class PickImageWidget extends StatelessWidget {
  const PickImageWidget(
      {super.key, this.pickedImage, required this.function, this.imageUrl});
  final XFile? pickedImage;
  final Function function;
  final String? imageUrl;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.fill,
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) => Center(
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            value: downloadProgress.progress),
                      ),
                    ),
                    errorWidget: (context, url, error) => Icon(Icons.error),
                  )
                // FancyShimmerImage(
                //     imageUrl: imageUrl!,
                //     boxFit: BoxFit.fill,
                //   )
                : pickedImage == null
                    ? Container(
                        decoration: BoxDecoration(
                          border: Border.all(),
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      )
                    : Image.file(
                        File(pickedImage!.path),
                        fit: BoxFit.fill,
                      ),
          ),
        ),
        Positioned(
          top: -5,
          right: -5,
          child: RoundedIconButton(
            function: () async {
              await function();
            },
            icon: Icons.add_a_photo_outlined,
            // color: Theme.of(context).errorColor,
          ),
        ),
      ],
    );
  }
}
