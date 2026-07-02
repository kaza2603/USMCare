import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ionicons/ionicons.dart';

import '../../root_screen.dart';
import '../../services/global_method.dart';
import '../../services/utils.dart';

// ignore: use_key_in_widget_constructors
class GoogleButton extends StatefulWidget {
  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  final _auth = FirebaseAuth.instance;

  Future<void> _googleSignIn() async {
    final googleSignIn = GoogleSignIn();
    final googleAccount = await googleSignIn.signIn();
    if (googleAccount != null) {
      final googleAuth = await googleAccount.authentication;
      if (googleAuth.accessToken != null && googleAuth.idToken != null) {
        try {
          // var date = DateTime.now().toString();
          // var dateparse = DateTime.parse(date);
          // var formattedDate =
          //     "${dateparse.day}-${dateparse.month}-${dateparse.year}";
          final authResult = await _auth.signInWithCredential(
              GoogleAuthProvider.credential(
                  idToken: googleAuth.idToken,
                  accessToken: googleAuth.accessToken));
          if (authResult.additionalUserInfo!.isNewUser) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(authResult.user!.uid)
                .set({
              'userId': authResult.user!.uid,
              'userName': authResult.user!.displayName,
              'userImage': authResult.user!.photoURL,
              'userEmail': authResult.user!.email!.toLowerCase(),
              'createdAt': Timestamp.now(),
              'userWish': [],
              'userCart': [],
            });
          }

          if (mounted) {
            Navigator.pushReplacementNamed(context, RootScreen.routeName);
          }
        } on FirebaseException catch (error) {
          if (mounted) {
            GlobalMethods.warningOrErrorDialog(
                subtitle: error.message.toString(),
                context: context,
                isError: true,
                fct: () {});
          }
          rethrow;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
            elevation: 1,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            // backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8), // <-- Radius
            ),
            padding: const EdgeInsets.all(10.0)),
        onPressed: () async {
          await _googleSignIn();
        },
        icon: const Icon(
          Ionicons.logo_google,
          color: Colors.red,
          size: 18,
        ),
        label: Text(
          "Sign in with google",
          style: TextStyle(color: Utils(context).color),
        ),
      ),
    );
    // Material(
    // // color: Colors.blue,
    // borderRadius: BorderRadius.circular(8),
    // color: Theme.of(context).scaffoldBackgroundColor,

    // child: InkWell(
    //   onTap: () {
    //     _googleSignIn();
    //   },
    //   child: Row(
    //     mainAxisAlignment: MainAxisAlignment.start,
    //     children: [
    //       const Padding(
    //           padding: EdgeInsets.all(12.0),
    //           child: Icon(LineAwesomeIcons.google_logo)),
    //       const SizedBox(
    //         width: 5,
    //       ),
    //       SubtitlesTextWidget(
    //         label: 'Sign in with Google',
    //         color: Utils(context).color,
    //         fontSize: 18,
    //       ),
    //       const SizedBox(
    //         width: 5,
    //       ),
    //     ],
    //   ),
    // ),
    // );
  }
}
