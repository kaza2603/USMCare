import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mailto/mailto.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/texts/subtitle_text.dart';
import '../widgets/texts/title_text.dart';
import 'assets_manager.dart';
import 'utils.dart';

class GlobalMethods {
  static String timeAgoFromTimeStamp({required Timestamp timestamp}) {
    DateTime now = DateTime.now();
    DateTime dateTime = timestamp.toDate();
    Duration difference = now.difference(dateTime);
    String formattedDate = '';

    if (difference.inDays > 0) {
      formattedDate =
          '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      formattedDate =
          '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      formattedDate =
          '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      formattedDate = 'just now';
    }
    return formattedDate;
  }

  // static String formatedTimeStampView({required Timestamp timestamp}) {
  //   DateTime dateTime = timestamp.toDate();

  //   final monthNames = {
  //     1: 'Jan',
  //     2: 'Feb',
  //     3: 'Mar',
  //     4: 'Apr',
  //     5: 'May',
  //     6: 'Jun',
  //     7: 'Jul',
  //     8: 'Aug',
  //     9: 'Sep',
  //     10: 'Oct',
  //     11: 'Nov',
  //     12: 'Dec',
  //   };

  //   String formattedDate =
  //       '${dateTime.day.toString().padLeft(2, '0')} ${monthNames[dateTime.month]} ${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';

  //   // Add AM/PM if you want to display it
  //   formattedDate += dateTime.hour >= 12 ? ' PM' : ' AM';
  //   return formattedDate;
  // }

  static Future<XFile?> pickImageFCT({required ImageSource imageSource}) async {
    final ImagePicker picker = ImagePicker();
    // Pick an image
    final XFile? image = await picker.pickImage(source: imageSource);

    return image;
  }

  static Future<void> showOrdersDialog(
      {required BuildContext context,
      required Function basicCourseOrders,
      required Function premiumCourseOrders,
      required bool mounted}) async {
    await showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Center(
              child: TitlesTextWidget(
                label: 'Choose option',
              ),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      await basicCourseOrders();
                      if (!mounted) {
                        return;
                      }
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.visibility),
                    label: const Text("Quick View"),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await premiumCourseOrders();
                      if (!mounted) {
                        return;
                      }
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.description),
                    label: const Text("Detailed View"),
                  ),
                ],
              ),
            ),
          );
        });
  }

  static Future<void> imagePickerDialog(
      {required BuildContext context,
      required Function cameraFCT,
      required Function galleryFCT,
      required Function removeFCT}) async {
    await showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Center(
              child: TitlesTextWidget(
                label: 'Choose option',
              ),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      cameraFCT();
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.camera),
                    label: const Text("Camera"),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      galleryFCT();
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.image),
                    label: const Text("Gallery"),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      removeFCT();
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    icon: const Icon(
                      Icons.remove_circle_outline,
                      color: Colors.red,
                    ),
                    label: const Text("Remove"),
                  ),
                ],
              ),
            ),
          );
        });
  }

  static Future<void> warningOrErrorDialog({
    required String subtitle,
    required Function fct,
    bool isError = false,
    IconData? iconData,
    Color? color,
    required BuildContext context,
  }) async {
    await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  isError ? AssetsManager.error : AssetsManager.warning,
                  height: 60,
                  width: 60,
                ),
                const SizedBox(
                  height: 15,
                ),
                SubtitlesTextWidget(
                  label: subtitle,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!isError)
                      TextButton(
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        child: SubtitlesTextWidget(
                          color: Colors.cyan,
                          label: 'Cancel'.toUpperCase(),
                          fontSize: 18,
                        ),
                      ),
                    TextButton(
                      onPressed: () {
                        fct();
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      child: const SubtitlesTextWidget(
                        color: Colors.red,
                        label: 'OK',
                        fontSize: 18,
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        });
  }

  static Future<void> openUrl({required Uri uri}) async {
    if (!await launchUrl(uri)) throw 'Could not launch $uri';
  }

  /// *Me */
  static Future<bool> onWillPopGoBack() async {
    DateTime? currentBackPressTime;
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime) > const Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(
        msg: "Tap again to exit",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
      );

      return Future.value(false);
    }
    return Future.value(true);
  }

  static Future<void> viewOrShareDialog(
      {required BuildContext context, required String url}) async {
    final Color color = Utils(context).color;
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: RichText(
                          text: TextSpan(
                              text: 'NOTE:',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color.fromARGB(255, 255, 81, 81),
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text:
                                      '  If you Face any error please reach us on:  ',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                TextSpan(
                                    text: 'khalilhunter232@gmail.com',
                                    // maxLines: 1,
                                    style: TextStyle(
                                        backgroundColor: Colors.blue.shade100,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                        color: Colors.blue.shade900),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () async {
                                        final mailtoLink = Mailto(
                                          to: ['khalilhunter2323@gmail.com'],
                                          // cc: ['cc1@example.com', 'cc2@example.com'],
                                          body: '...',
                                          subject: '...',
                                        );
                                        // Convert the Mailto instance into a string.
                                        // Use either Dart's string interpolation
                                        // or the toString() method.
                                        // await launch('$mailtoLink');
                                        await openUrl(
                                          uri: Uri.parse(mailtoLink.toString()),
                                        );
                                      }),
                              ]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  InkWell(
                    onTap: () async {
                      await openUrl(
                        uri: Uri.parse(url),
                      );
                    },
                    splashColor: Colors.purpleAccent,
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.link,
                            color: Colors.purpleAccent,
                          ),
                        ),
                        SubtitlesTextWidget(
                            label: 'Visit', color: color, fontSize: 22),
                        const Spacer(),
                        IconButton(
                          onPressed: () async {
                            Clipboard.setData(const ClipboardData(
                                text: 'khalilhunter2323@gmail.com'));
                            await Fluttertoast.showToast(
                              msg: "Text copied to clipboard",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.BOTTOM,
                            );
                          },
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Share.share('Check out this! $url');
                    },
                    splashColor: Colors.purpleAccent,
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Icon(
                            IconlyLight.send,
                            color: Colors.purpleAccent,
                          ),
                        ),
                        SubtitlesTextWidget(
                          label: 'Share link',
                          color: color,
                          fontSize: 18,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () async {
                            Clipboard.setData(
                              ClipboardData(text: url),
                            );
                            await Fluttertoast.showToast(
                              msg: "Text copied to clipboard",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.BOTTOM,
                            );
                          },
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        });
  }
}
