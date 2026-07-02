import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../admin/admin_register_screen.dart';
import '../../admin_screen.dart';
// Import the admin registration screen
import '../../consts/validators.dart';
import '../../loading_manager.dart';
import '../../root_screen.dart';
import '../../services/global_method.dart';
import '../../widgets/app_name_text.dart';
import '../../widgets/auth/google_button.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import 'MFAScreen.dart';
import 'forgot_password.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/LoginScreen';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;
  late final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    super.initState();
  }

  bool obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loginFct() async {
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();

    if (isValid) {
      setState(() {
        _isLoading = true;
      });
      try {
        final email = _emailController.text.trim().toLowerCase();
        final password = _passwordController.text.trim();

        // Firebase Authentication
        final UserCredential userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        final User? user = userCredential.user;

        if (user != null) {
          // Check if the user is an admin
          final adminSnapshot = await FirebaseFirestore.instance
              .collection('admins')
              .doc(user.uid)
              .get();

          if (adminSnapshot.exists) {
            // Navigate to Admin Dashboard
            Navigator.pushReplacementNamed(context, DashboardScreen.routeName);
          } else {
            // Navigate to RootScreen for regular users
            Navigator.pushReplacementNamed(context, MFAScreen.routeName);
          }

          Fluttertoast.showToast(
            msg: "Login Successful",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            fontSize: 16.0,
          );
        }
      } on FirebaseAuthException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message ?? "An error occurred",
          context: context,
          isError: true,
          fct: () {},
        );
        log('Error: ${error.message}');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: LoadingManager(
          isLoading: _isLoading,
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              physics: const BouncingScrollPhysics(),
              children: [
                const SizedBox(height: 40),
                const Center(child: AppNameTextWidget()),
                const SizedBox(height: 30),
                const TitlesTextWidget(label: 'Welcome Back', fontSize: 22),
                const SubtitlesTextWidget(
                  label: 'Let\'s get you logged in so you can start exploring.',
                  fontSize: 14,
                ),
                const SizedBox(height: 40),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email Input
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'youremail@gmail.com',
                          prefixIcon: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(IconlyLight.message),
                          ),
                          filled: true,
                        ),
                        validator: (value) {
                          return MyValidators.emailValidator(value);
                        },
                        onFieldSubmitted: (_) {
                          FocusScope.of(context)
                              .requestFocus(_passwordFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      // Password Input
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: '**********',
                          prefixIcon: const Icon(IconlyLight.password),
                          filled: true,
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscureText = !obscureText;
                              });
                            },
                            icon: Icon(
                              obscureText
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: (value) {
                          return MyValidators.passwordValidator(value);
                        },
                        onFieldSubmitted: (_) {
                          _loginFct();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // Sign In Button
                CustomElevatedButton(
                  buttonText: 'Sign In',
                  fct: _loginFct,
                  horizontalPadding: 10,
                  verticalPadding: 10,
                ),
                const SizedBox(height: 10),
                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                          context, ForgotPasswordScreen.routeName);
                    },
                    child: const SubtitlesTextWidget(
                      label: 'Forgot Password?',
                      textDecoration: TextDecoration.underline,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: SubtitlesTextWidget(
                    label: 'OR CONNECT USING',
                    fontSize: 18,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: kBottomNavigationBarHeight + 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: kBottomNavigationBarHeight,
                          child: FittedBox(child: GoogleButton()),
                        ),
                      ),
                      Expanded(
                        child: SizedBox(
                          height: kBottomNavigationBarHeight,
                          child: CustomElevatedButton(
                            buttonText: 'Guest?',
                            fct: () {
                              Navigator.pushReplacementNamed(
                                  context, RootScreen.routeName);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SubtitlesTextWidget(label: "Don't have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, RegisterScreen.routeName);
                      },
                      child: const SubtitlesTextWidget(
                        label: 'Sign Up',
                        textDecoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Admin Register Button
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                          context, AdminRegisterScreen.routeName);
                    },
                    child: const SubtitlesTextWidget(
                      label: 'Register as Admin',
                      fontStyle: FontStyle.italic,
                      textDecoration: TextDecoration.underline,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
