import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/address_model.dart';

class AddressProvider with ChangeNotifier {
  List<AddressModel> addressesList = [];
  List<AddressModel> get getAddressess {
    return [...addressesList];
  }

  AddressModel? chosenAddress;

  AddressModel? get getChosenAddress {
    return chosenAddress;
  }

  void setChosenAddress({required AddressModel addressModel}) {
    chosenAddress = addressModel;
    notifyListeners();
  }

  Future<List<AddressModel>> fetchAddresses() async {
    final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    final User? user = firebaseAuth.currentUser;
    if (user == null) {
      // GlobalMethods.errorDialog(
      //     subtitle: 'No user found, please login first', context: context);
      return addressesList;
    }
    try {
      final userDocRef =
          FirebaseFirestore.instance.collection('users').doc(user.uid);
      final addressesCollectionRef = userDocRef
          .collection('addresses')
          .orderBy('createdAt', descending: false);

      final addressesQuerySnapshot = await addressesCollectionRef.get();

      if (addressesQuerySnapshot.docs.isEmpty) {
        // Subcollection doesn't exist, handle it here
      } else {
        // Subcollection exists, loop through the documents and do something
        addressesList.clear();
        for (final addressDoc in addressesQuerySnapshot.docs) {
          final addressData = addressDoc.data();
          // log("addressData ${addressData}");
          // log("id is ${addressDoc.id}");
          addressesList.insert(
            0,
            AddressModel(
              id: addressDoc.id,
              addressTitle: addressData["title"],
              firstName: addressData["firstName"],
              lastName: addressData["lastName"],
              streetName: addressData["streetName"],
              zipCode: addressData["zipCode"],
              city: addressData["city"],
              phoneNumber: addressData["phoneNumber"],
              createdAt: addressData["createdAt"],
            ),
          );
        }
      }
      notifyListeners();
      return addressesList;
    } catch (error) {
      log("an error occurec $error");
      rethrow;
    }
  }
}
