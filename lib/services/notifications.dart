import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

class Notifications {
  static Future<void> sendPushMessage(
      String token, String body, String title) async {
    try {
      log("Test test sendPushMessage");
      await http.post(
          Uri.parse(
            'https://fcm.googleapis.com/fcm/send',
          ),
          headers: <String, String>{
            'Content-Type': 'application/json',
            'Authorization':
                "key=BABt8Nyk1LVjUKMbchvqZv_wD-DVxSah7U2piTygV1r7lR1AjGtmmeMy7MS-t4-LiGkOMUWYmudg4uv-b9qZSQY",
          },
          body: jsonEncode(
            <String, dynamic>{
              'priority': 'high',
              'data': <String, dynamic>{
                'click_action': "FLUTTER_NOTIFICATION_CLICK",
                'status': 'done',
                "body": body,
                "title": title,
              },
              "notification": <String, dynamic>{
                "title": title,
                "body": body,
                "andorid_channel_id": "id"
              },
              "to": token,
            },
          ));
    } catch (error) {
      log("error $error");
    }
  }

  static String? mtoken = "";
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static void requestPermission() async {
    await getToken();
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await getToken();
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      log('User granted provisional permission');
    } else {
      log("User declined or has not accepted permission");
    }
  }

  static Future<void> getToken() async {
    await FirebaseMessaging.instance.getToken().then((token) {
      mtoken = token;
      saveToken(token!);
    });
  }

  static void saveToken(String token) async {}
}
