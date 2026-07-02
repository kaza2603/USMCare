// import 'dart:io';

// import 'package:dotted_border/dotted_border.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:spring_store/consts/validators.dart';
// import 'package:spring_store/services/screen_size.dart';
// import 'package:spring_store/services/utils.dart';
// import 'package:spring_store/widgets/texts/subtitle_text.dart';
// import 'package:spring_store/widgets/texts/title_text.dart';
// import 'package:spring_store/widgets/custom_elevated_button.dart';
// import 'package:spring_store/widgets/go_back_widget.dart';
// import 'package:spring_store/widgets/rounded_icon_btn.dart';
// import 'package:uuid/uuid.dart';

// import '../consts/constants.dart';
// import '../loading_manager.dart';
// import '../services/global_method.dart';
// import '../widgets/row_btn_widget.dart';

// class UploadProductForm extends StatefulWidget {
//   static const routeName = '/UploadProductForm';

//   const UploadProductForm({super.key});

//   @override
//   State<UploadProductForm> createState() => _UploadProductFormState();
// }

// class _UploadProductFormState extends State<UploadProductForm> {
//   final _formKey = GlobalKey<FormState>();
//   String? _categoryValue;
//   String? _brandValue;
//   XFile? _pickedImage;
//   bool _isLoading = false;
//   String? url;
//   var uuid = const Uuid();
//   late TextEditingController
//       //  _categoryController,
//       //     _brandController,
//       _titleController,
//       _priceController,
//       _descriptionController,
//       _quantityController;

//   @override
//   void initState() {
//     // _categoryController = TextEditingController();
//     // _brandController = TextEditingController();
//     _titleController = TextEditingController();
//     _priceController = TextEditingController();
//     _descriptionController = TextEditingController();
//     _quantityController = TextEditingController();
//     super.initState();
//   }

//   @override
//   void dispose() {
//     // _categoryController.dispose();
//     // _brandController.dispose();
//     _titleController.dispose();
//     _priceController.dispose();
//     _descriptionController.dispose();
//     _quantityController.dispose();
//     super.dispose();
//   }

//   void clearForm() {
//     _titleController.clear();
//     _priceController.clear();
//     _descriptionController.clear();
//     _quantityController.clear();
//     _categoryValue = null;
//     _brandValue = null;
//     removePickedImage();
//   }

//   void removePickedImage() {
//     setState(() {
//       _pickedImage = null;
//     });
//   }

//   void _uploadProduct() async {
//     // final User? user = authInstance.currentUser;
//     // if (user == null) {
//     //   GlobalMethods.errorDialog(
//     //       subtitle: 'This option is restricted for signed in users only',
//     //       context: context);
//     //   return;
//     // }
//     if (_categoryValue == null || _brandValue == null) {
//       GlobalMethods.warningOrErrorDialog(
//         subtitle: 'Make sure to choose the correct brand and categories',
//         context: context,
//         fct: () {},
//         isError: true,
//       );
//       return;
//     }
//     final isValid = _formKey.currentState!.validate();
//     FocusScope.of(context).unfocus();

//     if (isValid) {
//       _formKey.currentState!.save();
//     }
//     if (isValid) {
//       _formKey.currentState!.save();
//       try {
//         if (_pickedImage == null) {
//           GlobalMethods.warningOrErrorDialog(
//             subtitle: 'Please pick an image',
//             context: context,
//             fct: () {},
//             isError: true,
//           );
//           return;
//         } else {
//           // setState(() {
//           //   _isLoading = true;
//           // });
//           // final ref = FirebaseStorage.instance
//           //     .ref()
//           //     .child('productsImages')
//           //     .child('${_titleController.text}.jpg');
//           // await ref.putFile(File(_pickedImage!.path));
//           // url = await ref.getDownloadURL();

//           // final User? user = _auth.currentUser;
//           // final _uid = user!.uid;
//           // final productId = uuid.v4();
//           // await FirebaseFirestore.instance
//           //     .collection('products')
//           //     .doc(productId)
//           //     .set({
//           //   'productId': productId,
//           //   'productTitle': _titleController.text,
//           //   'price': _priceController.text,
//           //   'productImage': url,
//           //   'productCategory': _categoryValue, //_categoryController.text,
//           //   'productBrand': _brandValue, // _brandController.text,
//           //   'productDescription': _descriptionController.text,
//           //   'productQuantity': _quantityController.text,
//           //   'userId': _uid,
//           //   "uploadedBy": user.displayName,
//           //   'createdAt': Timestamp.now(),
//           // });
//           Fluttertoast.showToast(
//               msg: "Product has been uploaded successfully ");
//         }
//       } catch (error) {
//         GlobalMethods.warningOrErrorDialog(
//           subtitle: "$error",
//           context: context,
//           fct: () {},
//           isError: true,
//         );
//         // print('error occured ${error}');
//       } finally {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

// // we can use provider package for this to manage the picked file, but it should be okay.
//   Future<void> localImagePicker() async {
//     GlobalMethods.imagePickerDialog(
//       context: context,
//       cameraFCT: () async {
//         _pickedImage =
//             await GlobalMethods.pickImageFCT(imageSource: ImageSource.camera);
//         setState(() {});
//       },
//       galleryFCT: () async {
//         _pickedImage =
//             await GlobalMethods.pickImageFCT(imageSource: ImageSource.gallery);
//         setState(() {});
//       },
//       removeFCT: () async {
//         setState(() {
//           _pickedImage = null;
//         });
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = ScreenSize.getScreenSize(context);
//     return LoadingManager(
//       isLoading: _isLoading,
//       child: Scaffold(
//         appBar: AppBar(
//           leading: const GoBackWidget(),
//           centerTitle: true,
//           elevation: 0,
//           backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//           title: const TitlesTextWidget(
//             label: "Upload a new product",
//           ),
//         ),
//         bottomSheet: WidgetsBinding.instance.window.viewInsets.bottom > 0.0
//             ? const SizedBox.shrink()
//             : RowButtonWidgets(
//                 btnText: "Upload product",
//                 roundedBtnFunction: clearForm,
//                 elevatedButtonFCT: () {
//                   _uploadProduct();
//                 },
//                 roundedBtnIcon: Icons.clear_rounded,
//               ),
//         body: GestureDetector(
//           onTap: () {
//             FocusScope.of(context).unfocus();
//           },
//           child: SafeArea(
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   const SizedBox(
//                     height: 20,
//                   ),
//                   /* Image picker here ***********************************/
//                   if (_pickedImage == null) ...[
//                     SizedBox(
//                       width: size.width * 0.4,
//                       height: size.width * 0.4,
//                       child: DottedBorder(
//                         strokeWidth: 1.6,
//                         color: Utils(context).color,
//                         borderType: BorderType.RRect,
//                         radius: const Radius.circular(12),
//                         padding: const EdgeInsets.all(6),
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 20),
//                           child: Column(
//                             children: [
//                               const Icon(
//                                 Icons.image_outlined,
//                                 size: 80,
//                                 color: Colors.blue,
//                               ),
//                               TextButton(
//                                 onPressed: () {
//                                   localImagePicker();
//                                 },
//                                 child: const Text("Pick product image"),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     )
//                   ] else ...[
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.file(
//                         File(
//                           _pickedImage!.path,
//                         ),
//                         // width: size.width * 0.7,
//                         height: size.width * 0.5,
//                         alignment: Alignment.center,
//                       ),
//                     ),
//                   ],
//                   if (_pickedImage != null) ...[
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         TextButton(
//                           onPressed: () {
//                             localImagePicker();
//                           },
//                           child: const Text("Pick another image"),
//                         ),
//                         TextButton(
//                           onPressed: () {
//                             removePickedImage();
//                           },
//                           child: const Text(
//                             "Remove image",
//                             style: TextStyle(color: Colors.red),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                   Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Container(
//                       color: Theme.of(context).inputDecorationTheme.fillColor,
//                       child: Padding(
//                         padding: const EdgeInsets.all(8.0),
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             DropdownButton<String>(
//                               items: Constants.categoriesDropDownList,
//                               hint: const Text('Select a Category'),
//                               value: _categoryValue,
//                               onChanged: (String? value) {
//                                 setState(() {
//                                   _categoryValue = value;
//                                 });
//                               },
//                             ),
//                             DropdownButton<String>(
//                               items: Constants.brandsDropDownList,
//                               hint: const Text('Select a Brand'),
//                               value: _brandValue,
//                               onChanged: (String? value) {
//                                 setState(() {
//                                   _brandValue = value;
//                                 });
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   Padding(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         children: [
//                           TextFormField(
//                             controller: _titleController,
//                             key: const ValueKey('Title'),
//                             maxLength: 80,
//                             minLines: 1,
//                             maxLines: 2,
//                             keyboardType: TextInputType.multiline,
//                             textInputAction: TextInputAction.newline,
//                             decoration: const InputDecoration(
//                               filled: true,
//                               contentPadding: EdgeInsets.all(12),
//                               hintText: 'Product Title',
//                             ),
//                             validator: (value) {
//                               return MyValidators.uploadProdTexts(
//                                   value: value,
//                                   toBeReturnedString:
//                                       "Please enter a valid title");
//                             },
//                           ),
//                           const SizedBox(
//                             height: 10,
//                           ),
//                           Row(
//                             children: [
//                               Flexible(
//                                 flex: 1,
//                                 child: TextFormField(
//                                   controller: _priceController,
//                                   key: const ValueKey('Price \$'),
//                                   keyboardType: TextInputType.number,
//                                   inputFormatters: <TextInputFormatter>[
//                                     FilteringTextInputFormatter.allow(
//                                         RegExp(r'^(\d+)?\.?\d{0,2}'))
//                                   ],
//                                   decoration: const InputDecoration(
//                                       filled: true,
//                                       contentPadding: EdgeInsets.all(12),
//                                       hintText: 'Price',
//                                       prefix: SubtitlesTextWidget(
//                                         label: "\$ ",
//                                         color: Colors.blue,
//                                         fontSize: 16,
//                                       )),
//                                   validator: (value) {
//                                     return MyValidators.uploadProdTexts(
//                                         value: value,
//                                         toBeReturnedString: "Price is missing");
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(
//                                 width: 10,
//                               ),
//                               Flexible(
//                                 flex: 1,
//                                 child: TextFormField(
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.digitsOnly
//                                   ],
//                                   controller: _quantityController,
//                                   keyboardType: TextInputType.number,
//                                   key: const ValueKey('Quantity'),
//                                   decoration: const InputDecoration(
//                                     filled: true,
//                                     contentPadding: EdgeInsets.all(12),
//                                     hintText: 'Qty',
//                                   ),
//                                   validator: (value) {
//                                     return MyValidators.uploadProdTexts(
//                                         value: value,
//                                         toBeReturnedString:
//                                             "Quantity is missed");
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),

//                           const SizedBox(height: 15),
//                           TextFormField(
//                             key: const ValueKey('Description'),
//                             controller: _descriptionController,
//                             minLines: 3,
//                             maxLines: 8,
//                             maxLength: 1000,
//                             textCapitalization: TextCapitalization.sentences,
//                             decoration: const InputDecoration(
//                               filled: true,
//                               contentPadding: EdgeInsets.all(12),
//                               hintText: 'Product description',
//                             ),
//                             validator: (value) {
//                               return MyValidators.uploadProdTexts(
//                                   value: value,
//                                   toBeReturnedString: "Description is missed");
//                             },
//                             onTap: () {
//                               // final RenderBox renderBox =
//                               //     context.findRenderObject() as RenderBox;
//                               // final offset = renderBox.localToGlobal(Offset.zero);
//                               // Scrollable.ensureVisible(
//                               //   context,
//                               //   alignment:165,
//                               //   duration: const Duration(milliseconds: 300),
//                               //   curve: Curves.bounceIn
//                               // );
//                             },
//                           ),
//                           //    SizedBox(height: 10),
//                         ],
//                       ),
//                     ),
//                   ),
//                   // const SizedBox(
//                   //   height: 50,
//                   // )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
