import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../../services/assets_manager.dart';
import '../../loading_manager.dart';
import '../../models/address_model.dart';
import '../../providers/address_provider.dart';
import '../../services/global_method.dart';
import '../../services/screen_size.dart';
import '../../widgets/texts/title_text.dart';
import '../../widgets/go_back_widget.dart';

class BillingAddressScreen extends StatefulWidget {
  static const routeName = '/BillingAddressScreen';
  const BillingAddressScreen({super.key, this.addressModel});
  final AddressModel? addressModel;
  @override
  State<BillingAddressScreen> createState() => _BillingAddressScreenState();
}

class _BillingAddressScreenState extends State<BillingAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  late TextEditingController _addressTitleNameTextController,
      _firstNameTextController,
      _lastNameTextController,
      _addressStreetTextController,
      _zipCodeTextController,
      _cityTextController,
      _phoneNumberTextController;
  late FocusNode _addressTitleNameFocusNode,
      _firstNameFocusNode,
      _lastNameFocusNode,
      _addressStreetFocusNode,
      _zipCodeFocusNode,
      _cityFocusNode,
      _phoneNumberFocusNode;

  @override
  void initState() {
    _addressTitleNameTextController = TextEditingController(
      text: widget.addressModel?.addressTitle,
    );
    _firstNameTextController = TextEditingController(
      text: widget.addressModel?.firstName,
    );
    _lastNameTextController = TextEditingController(
      text: widget.addressModel?.lastName,
    );
    _addressStreetTextController =
        TextEditingController(text: widget.addressModel?.streetName);
    _zipCodeTextController = TextEditingController(
      text: widget.addressModel?.zipCode,
    );
    _cityTextController = TextEditingController(
      text: widget.addressModel?.city,
    );
    _phoneNumberTextController =
        TextEditingController(text: widget.addressModel?.phoneNumber);
    // FocusNodes
    _addressTitleNameFocusNode = FocusNode();
    _firstNameFocusNode = FocusNode();
    _lastNameFocusNode = FocusNode();
    _addressStreetFocusNode = FocusNode();
    _zipCodeFocusNode = FocusNode();
    _cityFocusNode = FocusNode();
    _phoneNumberFocusNode = FocusNode();
    super.initState();
  }

  @override
  void dispose() {
    _addressTitleNameTextController.dispose();
    _firstNameTextController.dispose();
    _lastNameTextController.dispose();
    _addressStreetTextController.dispose();
    _zipCodeTextController.dispose();
    _cityTextController.dispose();
    _phoneNumberTextController.dispose();
// focus nodes
    _addressTitleNameFocusNode.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _addressStreetFocusNode.dispose();
    _zipCodeFocusNode.dispose();
    _cityFocusNode.dispose();
    _phoneNumberFocusNode.dispose();
    super.dispose();
  }

  Future<void> confirmNewAddress() async {
    log("Confirm address? ");
    final addressProvider =
        Provider.of<AddressProvider>(context, listen: false);
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();
    FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    final User? user = firebaseAuth.currentUser;
    if (user == null || !isValid) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    _formKey.currentState!.save();
    try {
      final userDocRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final addressesCollectionRef = userDocRef.collection('addresses');

      await addressesCollectionRef.add({
        "title": _addressTitleNameTextController.text,
        "firstName": _firstNameTextController.text,
        "lastName": _lastNameTextController.text,
        "streetName": _addressStreetTextController.text,
        "zipCode": _zipCodeTextController.text,
        "city": _cityTextController.text,
        "phoneNumber": _phoneNumberTextController.text,
        "createdAt": Timestamp.now(),
      });
      await addressProvider.fetchAddresses();
      if (!mounted) return;
      Fluttertoast.showToast(msg: "Address has been added");
      Navigator.pop(context);
    } on FirebaseAuthException catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.message.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
      log('error occured ${error.message}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> editAddress() async {
    log("Edit Address? ");
    final addressProvider =
        Provider.of<AddressProvider>(context, listen: false);
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();
    FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    final User? user = firebaseAuth.currentUser;
    if (user == null || !isValid) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    _formKey.currentState!.save();
    try {
      final addressDocRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses')
          .doc(widget.addressModel!.id);

      await GlobalMethods.warningOrErrorDialog(
        color: Colors.blue,
        iconData: Icons.map_outlined,
        context: context,
        subtitle: "Confirm changes?",
        fct: () async {
          await addressDocRef.update({
            "title": _addressTitleNameTextController.text,
            "firstName": _firstNameTextController.text,
            "lastName": _lastNameTextController.text,
            "streetName": _addressStreetTextController.text,
            "zipCode": _zipCodeTextController.text,
            "city": _cityTextController.text,
            "phoneNumber": _phoneNumberTextController.text,
            "createdAt": Timestamp.now(),
          });
          await addressProvider.fetchAddresses();
          Fluttertoast.showToast(msg: "Address has been updated succefully");
          if (!mounted) return;
          Navigator.pop(context);
        },
      );
    } on FirebaseAuthException catch (error) {
      GlobalMethods.warningOrErrorDialog(
        subtitle: error.message.toString(),
        context: context,
        isError: true,
        fct: () {},
      );
      log('error occured ${error.message}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.getScreenSize(context);
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const TitlesTextWidget(label: 'Billing Address'),
          leading: const GoBackWidget(),
        ),
        body: LoadingManager(
          isLoading: _isLoading,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Image.asset(
                  AssetsManager.addressMap,
                  height: size.width * 0.5,
                ),
                const SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          focusNode: _addressTitleNameFocusNode,
                          textInputAction: TextInputAction.next,
                          controller: _addressTitleNameTextController,
                          decoration: const InputDecoration(
                            hintText: "Address title",
                            filled: true,
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter a title for your address';
                            }
                            return null;
                          },
                          onFieldSubmitted: (value) {
                            _addressTitleNameFocusNode.unfocus();
                            _firstNameFocusNode.requestFocus();
                          },
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: TextFormField(
                                focusNode: _firstNameFocusNode,
                                textInputAction: TextInputAction.next,
                                controller: _firstNameTextController,
                                decoration: const InputDecoration(
                                  hintText: "First name",
                                  filled: true,
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please enter your First Name';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (value) {
                                  _firstNameFocusNode.unfocus();
                                  _lastNameFocusNode.requestFocus();
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 7,
                            ),
                            Flexible(
                              child: TextFormField(
                                focusNode: _lastNameFocusNode,
                                textInputAction: TextInputAction.next,
                                controller: _lastNameTextController,
                                decoration: const InputDecoration(
                                  hintText: "Last name",
                                  filled: true,
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please enter your Last Name';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (value) {
                                  _lastNameFocusNode.unfocus();
                                  _addressStreetFocusNode.requestFocus();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                          focusNode: _addressStreetFocusNode,
                          textInputAction: TextInputAction.next,
                          controller: _addressStreetTextController,
                          decoration: const InputDecoration(
                            hintText: "Street name",
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your address';
                            }
                            return null;
                          },
                          onFieldSubmitted: (value) {
                            _addressStreetFocusNode.unfocus();
                            _zipCodeFocusNode.requestFocus();
                          },
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: TextFormField(
                                focusNode: _zipCodeFocusNode,
                                textInputAction: TextInputAction.next,
                                controller: _zipCodeTextController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9]'))
                                ],
                                decoration: const InputDecoration(
                                  hintText: "Zip code",
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please enter your zip code';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (value) {
                                  _zipCodeFocusNode.unfocus();
                                  _cityFocusNode.requestFocus();
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 7,
                            ),
                            Flexible(
                              child: TextFormField(
                                focusNode: _cityFocusNode,
                                textInputAction: TextInputAction.next,
                                controller: _cityTextController,
                                decoration: const InputDecoration(
                                  hintText: "City",
                                ),
                                validator: (value) {
                                  if (value!.isEmpty) {
                                    return 'Please enter your city';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (value) {
                                  _cityFocusNode.unfocus();
                                  _phoneNumberFocusNode.requestFocus();
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10.0),
                        TextFormField(
                          focusNode: _phoneNumberFocusNode,
                          keyboardType: TextInputType.number,
                          controller: _phoneNumberTextController,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                          ],
                          decoration: const InputDecoration(
                            filled: true,
                            hintText: "Phone number",
                          ),
                          validator: (value) {
                            if (value!.isEmpty) {
                              return 'Please enter your Phone number';
                            }
                            return null;
                          },
                          onFieldSubmitted: (value) async {
                            if (widget.addressModel == null) {
                              await confirmNewAddress();
                              return;
                            }
                            await editAddress();
                          },
                        ),
                        const SizedBox(height: 26.0),
                        SizedBox(
                          width: double.infinity,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.all(
                                  14.0,
                                ),
                              ),
                              onPressed: () async {
                                if (widget.addressModel == null) {
                                  await confirmNewAddress();
                                  return;
                                }
                                await editAddress();
                              },
                              icon: const Icon(Icons.check),
                              label: Text(
                                widget.addressModel == null
                                    ? "Confirm new Address"
                                    : "Edit address",
                              ),
                            ),
                          ),
                        ),

                        // ElevatedButton(
                        //   child: const SubtitlesTextWidget(
                        //     label: 'Save',
                        //     color: Colors.white,
                        //   ),
                        //   onPressed: () {
                        //     if (_formKey.currentState!.validate()) {
                        //       // Save the billing address data here
                        //       // You could use a database or some other storage method
                        //       // For now, just print the data to the console
                        //       log('Name: ${_firstNameTextController.text}');
                        //       log('Address: ${_lastNameTextController.text}');
                        //       log('City: ${_addressStreetTextController.text}');
                        //       log('Zip Code: ${_zipCodeTextController.text}');
                        //       log('Zip Code: ${_cityTextController.text}');
                        //     }
                        //   },
                        // ),
                      ],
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
