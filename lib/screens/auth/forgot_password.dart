import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../consts/validators.dart';
import '../../loading_manager.dart';
import '../../services/assets_manager.dart';
import '../../services/global_method.dart';
import '../../services/screen_size.dart';
import '../../widgets/app_name_text.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/go_back_widget.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';

class ForgotPasswordScreen extends StatefulWidget {
  static const routeName = '/ForgotPasswordScreen';
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController _emailController;
  bool _isLoading = false;
  late final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    _emailController = TextEditingController();

    super.initState();
  }

  @override
  void dispose() {
    if (mounted) {
      _emailController.dispose();
    }
    super.dispose();
  }

  Future<void> _forgetPassFCT() async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    // final User? user = _auth.currentUser;
    if (_emailController.text.isEmpty || !_emailController.text.contains("@")) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: 'Please enter a valid email address',
        context: context,
        fct: () {},
        isError: false,
      );
    } else {
      setState(() {
        _isLoading = true;
      });
      try {
        await auth
            .sendPasswordResetEmail(email: _emailController.text.toLowerCase())
            .then((value) {
          Fluttertoast.showToast(
              msg: "An email has been sent to your email address",
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM,
              // timeInSecForIosWeb: 1,
              // backgroundColor: Colors.red,
              // textColor: Colors.white,
              fontSize: 16.0);
        });
      } on FirebaseException catch (err) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: err.message.toString(),
          context: context,
          fct: () {},
          isError: true,
        );
      } catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.toString(),
          context: context,
          fct: () {},
          isError: true,
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.getScreenSize(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const AppNameTextWidget(
          fontSize: 22,
        ),
        leading: const GoBackWidget(),
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: LoadingManager(
          isLoading: _isLoading,
          child: SafeArea(
            child: ListView(
              // shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              physics: const BouncingScrollPhysics(),
              children: [
                // Section 1 - Header
                const SizedBox(
                  height: 10,
                ),
                Image.asset(
                  AssetsManager.forgotPassword,
                  width: size.width * 0.6,
                  height: size.width * 0.6,
                ),
                const SizedBox(
                  height: 10,
                ),
                const TitlesTextWidget(
                  label: 'Forgot password',
                  fontSize: 22,
                ),
                const SubtitlesTextWidget(
                  label:
                      'Please enter the email address you\'d like your password reset information sent to',
                  fontSize: 14,
                ),
                const SizedBox(
                  height: 40,
                ),
                // Section 2 - Form
                // Email
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _emailController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'youremail@email.com',
                          prefixIcon: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(IconlyLight.message),
                          ),
                          filled: true,
                        ),
                        // validator: (v) {
                        //   if (v!.isEmpty || !v.contains('@')) {
                        //     return 'Please enter a valid email address';
                        //   } else {
                        //     return null;
                        //   }
                        // },
                        validator: (value) {
                          return MyValidators.emailValidator(value);
                        },
                        onFieldSubmitted: (_) {
                          // Move focus to the next field when the "next" button is pressed
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),
                // Forget password button
                CustomElevatedButton(
                  elevation: 1,
                  horizontalPadding: 10,
                  verticalPadding: 10,
                  buttonText: "Request reset link",
                  // color: Colors.blue,
                  // textColor: Colors.white,
                  fct: () {
                    _forgetPassFCT();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
