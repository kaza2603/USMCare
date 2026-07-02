/*import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import '../../consts/validators.dart';
import '../../loading_manager.dart';
import '../../root_screen.dart';
import 'package:shopsmart_users_en/services/global_method.dart';
import '../../services/assets_manager.dart';
import '../../services/screen_size.dart';
import '../../widgets/app_name_text.dart';
import '../../widgets/auth/pick_image_widget.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/go_back_widget.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import 'dart:developer';

class RegisterScreen extends StatefulWidget {
  static const routeName = '/RegisterScreen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final TextEditingController _displayNameController,
      _emailController,
      _passwordController,
      _repeatPassController;
  bool obscureText = true;
  late final FocusNode _displayNameFocusNode,
      _emailFocusNode,
      _passwordFocusNode,
      _repeatPasswordFocusNode;
  late final _formKey = GlobalKey<FormState>();
  XFile? _pickedImage;
  String? userImageUrl;
  bool _isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  @override
  void initState() {
    _displayNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _repeatPassController = TextEditingController();
    // Focus nodes
    _displayNameFocusNode = FocusNode();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    _repeatPasswordFocusNode = FocusNode();
    super.initState();
  }

  @override
  void dispose() {
    if (mounted) {
      _displayNameController.dispose();
      _emailController.dispose();
      _passwordController.dispose();
      _repeatPassController.dispose();
      // Focus Nodes
      _displayNameFocusNode.dispose();
      _emailFocusNode.dispose();
      _passwordFocusNode.dispose();
      _repeatPasswordFocusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _registerFct() async {
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();
    if (isValid) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState!.save();
      try {
        if (_pickedImage == null) {
          GlobalMethods.warningOrErrorDialog(
              subtitle: "Make sure to pick up an image first",
              context: context,
              fct: () {},
              isError: true);
          return;
        } else {
          setState(() {
            _isLoading = true;
          });
          final ref = FirebaseStorage.instance
              .ref()
              .child('usersImages')
              .child('${_emailController.text}.jpg');
          await ref.putFile(File(_pickedImage!.path));
          userImageUrl = await ref.getDownloadURL();
        }
        await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.toLowerCase().trim(),
          password: _passwordController.text.trim(),
        );
        final User? user = _auth.currentUser;
        final uid = user!.uid;
        user.updateDisplayName(_displayNameController.text);
        user.reload();
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'userId': uid,
          'userName': _displayNameController.text,
          'userImage': userImageUrl,
          'userEmail': _emailController.text.toLowerCase(),
          'createdAt': Timestamp.now(),
          'userWish': [],
          'userCart': [],
        });
        if (mounted) {
          Fluttertoast.showToast(
            msg: "Account has been successfully created",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            fontSize: 16.0,
          );
          Navigator.pushReplacementNamed(context, RootScreen.routeName);
        }
      } on FirebaseAuthException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message.toString(),
          context: context,
          fct: () {},
          isError: true,
        );
      } on FirebaseException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message.toString(),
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

  Future<void> localImagePicker() async {
    GlobalMethods.imagePickerDialog(
      context: context,
      cameraFCT: () async {
        _pickedImage =
            await GlobalMethods.pickImageFCT(imageSource: ImageSource.camera);
        setState(() {});
      },
      galleryFCT: () async {
        _pickedImage =
            await GlobalMethods.pickImageFCT(imageSource: ImageSource.gallery);
        setState(() {});
      },
      removeFCT: () async {
        setState(() {
          _pickedImage = null;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.getScreenSize(context);
    return Scaffold(
      appBar: AppBar(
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
                const Center(
                  child: AppNameTextWidget(),
                ),
                const SizedBox(
                  height: 30,
                ),
                const TitlesTextWidget(
                  label: 'Welcome',
                  fontSize: 22,
                ),
                const SubtitlesTextWidget(
                  label:
                      'Sign up now to receive special offers and updates from our app',
                  fontSize: 14,
                ),
                const SizedBox(
                  height: 20,
                ),
                // Image picker
                Center(
                  child: SizedBox(
                    height: size.width * 0.3,
                    width: size.width * 0.3,
                    child: PickImageWidget(
                      function: () {
                        localImagePicker();
                      },
                      pickedImage: _pickedImage,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                // Section 2 - Form
                // Email
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _displayNameController,
                        focusNode: _displayNameFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        decoration: InputDecoration(
                          hintText: 'user123',
                          prefixIcon: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(IconlyLight.profile),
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
                          return MyValidators.displayNamevalidator(value);
                        },
                        onFieldSubmitted: (_) {
                          // Move focus to the next field when the "next" button is pressed
                          FocusScope.of(context).requestFocus(_emailFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'youremail@student.usm.my',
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
                          FocusScope.of(context)
                              .requestFocus(_passwordFocusNode);
                        },
                      ),

                      const SizedBox(height: 16),
                      // Password
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: "Password",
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
                          // Move focus to the next field when the "next" button is pressed
                          FocusScope.of(context)
                              .requestFocus(_repeatPasswordFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      // REPEAT PASS TEXT FIELD
                      TextFormField(
                        controller: _repeatPassController,
                        focusNode: _repeatPasswordFocusNode,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: "Repeat password",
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
                          return MyValidators.repeatPasswordValidator(
                            value: value,
                            password: _passwordController.text,
                          );
                        },
                        onFieldSubmitted: (_) async {
                          // Move focus to the next field when the "next" button is pressed
                          await _registerFct();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 30,
                ),
                // Sign In button
                CustomElevatedButton(
                  elevation: 1, horizontalPadding: 10,
                  verticalPadding: 10,
                  buttonText: 'Sign up',
                  // color: Colors.blue,
                  // textColor: Colors.white,
                  fct: () {
                    _registerFct();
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
*/
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import '../../consts/validators.dart';
import '../../loading_manager.dart';
import '../../root_screen.dart';
import 'package:shopsmart_users_en/services/global_method.dart';
import '../../services/assets_manager.dart';
import '../../services/screen_size.dart';
import '../../widgets/app_name_text.dart';
import '../../widgets/auth/pick_image_widget.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/go_back_widget.dart';
import '../../widgets/texts/subtitle_text.dart';
import '../../widgets/texts/title_text.dart';
import 'dart:developer';

class RegisterScreen extends StatefulWidget {
  static const routeName = '/RegisterScreen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final TextEditingController _displayNameController,
      _emailController,
      _passwordController,
      _repeatPassController,
      _phoneController;
  bool obscureText = true;
  late final FocusNode _displayNameFocusNode,
      _emailFocusNode,
      _passwordFocusNode,
      _repeatPasswordFocusNode,
      _phoneFocusNode;
  late final _formKey = GlobalKey<FormState>();
  XFile? _pickedImage;
  String? userImageUrl;
  bool _isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    _displayNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _repeatPassController = TextEditingController();
    _phoneController = TextEditingController();
    // Focus nodes
    _displayNameFocusNode = FocusNode();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
    _repeatPasswordFocusNode = FocusNode();
    _phoneFocusNode = FocusNode();
    super.initState();
  }

  @override
  void dispose() {
    if (mounted) {
      _displayNameController.dispose();
      _emailController.dispose();
      _passwordController.dispose();
      _repeatPassController.dispose();
      _phoneController.dispose();
      // Focus Nodes
      _displayNameFocusNode.dispose();
      _emailFocusNode.dispose();
      _passwordFocusNode.dispose();
      _repeatPasswordFocusNode.dispose();
      _phoneFocusNode.dispose();
    }
    super.dispose();
  }

  Future<void> _registerFct() async {
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();
    if (isValid) {
      setState(() {
        _isLoading = true;
      });
      _formKey.currentState!.save();
      try {
        if (_pickedImage == null) {
          GlobalMethods.warningOrErrorDialog(
              subtitle: "Make sure to pick up an image first",
              context: context,
              fct: () {},
              isError: true);
          return;
        } else {
          setState(() {
            _isLoading = true;
          });
          final ref = FirebaseStorage.instance
              .ref()
              .child('usersImages')
              .child('${_emailController.text}.jpg');
          await ref.putFile(File(_pickedImage!.path));
          userImageUrl = await ref.getDownloadURL();
        }
        await _auth.createUserWithEmailAndPassword(
          email: _emailController.text.toLowerCase().trim(),
          password: _passwordController.text.trim(),
        );
        final User? user = _auth.currentUser;
        final uid = user!.uid;
        user.updateDisplayName(_displayNameController.text);
        user.reload();
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'userId': uid,
          'userName': _displayNameController.text,
          'userImage': userImageUrl,
          'userEmail': _emailController.text.toLowerCase(),
          'userPhone': _phoneController.text.trim(),
          'createdAt': Timestamp.now(),
          'userWish': [],
          'userCart': [],
        });
        if (mounted) {
          Fluttertoast.showToast(
            msg: "Account has been successfully created",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            fontSize: 16.0,
          );
          Navigator.pushReplacementNamed(context, RootScreen.routeName);
        }
      } on FirebaseAuthException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message.toString(),
          context: context,
          fct: () {},
          isError: true,
        );
      } on FirebaseException catch (error) {
        GlobalMethods.warningOrErrorDialog(
          subtitle: error.message.toString(),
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

  Future<void> localImagePicker() async {
    GlobalMethods.imagePickerDialog(
      context: context,
      cameraFCT: () async {
        _pickedImage =
            await GlobalMethods.pickImageFCT(imageSource: ImageSource.camera);
        setState(() {});
      },
      galleryFCT: () async {
        _pickedImage =
            await GlobalMethods.pickImageFCT(imageSource: ImageSource.gallery);
        setState(() {});
      },
      removeFCT: () async {
        setState(() {
          _pickedImage = null;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.getScreenSize(context);
    return Scaffold(
      appBar: AppBar(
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
              padding: const EdgeInsets.symmetric(horizontal: 24),
              physics: const BouncingScrollPhysics(),
              children: [
                const Center(
                  child: AppNameTextWidget(),
                ),
                const SizedBox(
                  height: 30,
                ),
                const TitlesTextWidget(
                  label: 'Welcome',
                  fontSize: 22,
                ),
                const SubtitlesTextWidget(
                  label:
                      'Sign up now to receive special offers and updates from our app',
                  fontSize: 14,
                ),
                const SizedBox(
                  height: 20,
                ),
                Center(
                  child: SizedBox(
                    height: size.width * 0.3,
                    width: size.width * 0.3,
                    child: PickImageWidget(
                      function: () {
                        localImagePicker();
                      },
                      pickedImage: _pickedImage,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _displayNameController,
                        focusNode: _displayNameFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.name,
                        decoration: InputDecoration(
                          hintText: 'user123',
                          prefixIcon: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(IconlyLight.profile),
                          ),
                          filled: true,
                        ),
                        validator: (value) {
                          return MyValidators.displayNamevalidator(value);
                        },
                        onFieldSubmitted: (_) {
                          FocusScope.of(context).requestFocus(_emailFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'youremail@student.usm.my',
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
                          FocusScope.of(context).requestFocus(_phoneFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        focusNode: _phoneFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: '+60123456789',
                          prefixIcon: Container(
                            padding: const EdgeInsets.all(12),
                            child: const Icon(IconlyLight.call),
                          ),
                          filled: true,
                        ),
                        validator: (value) {
                          return MyValidators.phoneValidator(value);
                        },
                        onFieldSubmitted: (_) {
                          FocusScope.of(context)
                              .requestFocus(_passwordFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: "Password",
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
                          FocusScope.of(context)
                              .requestFocus(_repeatPasswordFocusNode);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _repeatPassController,
                        focusNode: _repeatPasswordFocusNode,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.visiblePassword,
                        obscureText: obscureText,
                        decoration: InputDecoration(
                          hintText: "Repeat password",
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
                          return MyValidators.repeatPasswordValidator(
                            value: value,
                            password: _passwordController.text,
                          );
                        },
                        onFieldSubmitted: (_) async {
                          await _registerFct();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 30,
                ),
                CustomElevatedButton(
                  elevation: 1,
                  horizontalPadding: 10,
                  verticalPadding: 10,
                  buttonText: 'Sign up',
                  fct: () {
                    _registerFct();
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
