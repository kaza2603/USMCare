import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';

class AddressModel with ChangeNotifier {
  final String id,
      addressTitle,
      firstName,
      lastName,
      streetName,
      zipCode,
      city,
      phoneNumber;
  final Timestamp createdAt;
  AddressModel({
    required this.id,
    required this.addressTitle,
    required this.firstName,
    required this.lastName,
    required this.streetName,
    required this.zipCode,
    required this.city,
    required this.phoneNumber,
    required this.createdAt,
  });
}
