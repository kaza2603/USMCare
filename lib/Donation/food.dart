import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart'; // For Firebase Storage
import 'package:cloud_firestore/cloud_firestore.dart'; // For Firestore
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart'; // For input formatters
import 'package:intl/intl.dart'; // For date formatting

class FoodDonationScreen extends StatefulWidget {
  static const routeName = '/DonateFoodUser';
  const FoodDonationScreen({super.key});

  @override
  _DonateFoodPageState createState() => _DonateFoodPageState();
}

class _DonateFoodPageState extends State<FoodDonationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, String>> foodDonations = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  XFile? _pickedFoodImage;
  XFile? _pickedConfirmationLetter;

  @override
  void initState() {
    super.initState();
    _fetchFoodDonations();
  }

  Future<void> _fetchFoodDonations() async {
    QuerySnapshot snapshot = await _firestore.collection("foodDonations").get();
    List<Map<String, String>> foodDonationsList = [];

    for (var doc in snapshot.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      foodDonationsList.add({
        "titleFood": data["titleFood"],
        "descriptionFood": data["descriptionFood"],
        "quantityFood": data["quantityFood"],
        "imageFood": data["imageFood"],
        "confirmationLetter": data["confirmationLetter"],
        "dateTime": data["dateTime"],
      });
    }

    setState(() {
      foodDonations = foodDonationsList;
    });
  }

  Future<void> _pickImage({required bool isFoodImage}) async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage =
        await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        if (isFoodImage) {
          _pickedFoodImage = pickedImage;
        } else {
          _pickedConfirmationLetter = pickedImage;
        }
      });
    }
  }

  Future<String> _uploadImage(File imageFile) async {
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('foodDonations/${DateTime.now().millisecondsSinceEpoch}');
    await storageRef.putFile(imageFile);
    return await storageRef.getDownloadURL();
  }

  Future<void> _createFoodDonation() async {
    if (_titleController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _quantityController.text.isNotEmpty &&
        _pickedFoodImage != null &&
        _pickedConfirmationLetter != null &&
        int.tryParse(_quantityController.text) != null) {
      try {
        String foodImageUrl = await _uploadImage(File(_pickedFoodImage!.path));
        String confirmationLetterUrl =
            await _uploadImage(File(_pickedConfirmationLetter!.path));

        final newFoodDonation = {
          "imageFood": foodImageUrl,
          "confirmationLetter": confirmationLetterUrl,
          "titleFood": _titleController.text,
          "descriptionFood": _descriptionController.text,
          "quantityFood": _quantityController.text,
          "dateTime": DateTime.now().toIso8601String(),
        };

        await _firestore.collection("foodDonations").add(newFoodDonation);

        setState(() {
          foodDonations.add(newFoodDonation);
        });

        _titleController.clear();
        _descriptionController.clear();
        _quantityController.clear();
        Navigator.pop(context);
        _fetchFoodDonations();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error creating donation: $e")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please fill all fields and upload images')),
      );
    }
  }

  String formatDate(String dateTime) {
    DateTime parsedDateTime = DateTime.parse(dateTime);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(parsedDateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text("Food Donation List"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 70,
              child: Image.asset("assets/images/bag/imageLogoBar.png",
                  fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Number of items per row
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 10.0,
                  childAspectRatio: 0.75, // Adjust ratio to control card height
                ),
                itemCount: foodDonations.length,
                itemBuilder: (context, index) {
                  var donation = foodDonations[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: InkWell(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          donation["imageFood"] != null
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8)),
                                  child: Image.network(
                                    donation["imageFood"]!,
                                    height:
                                        100, // Set fixed height for the image
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(
                                  Icons.fastfood,
                                  size: 60,
                                  color: Colors.orangeAccent,
                                ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  donation["titleFood"]!,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  "Place: ${donation["descriptionFood"]}",
                                  style: const TextStyle(fontSize: 10),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  "Quantity: ${donation["quantityFood"]}",
                                  style: const TextStyle(fontSize: 10),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  "Date: ${formatDate(donation["dateTime"]!)}",
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("Create Food Donation"),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextField(
                              controller: _titleController,
                              decoration:
                                  const InputDecoration(labelText: "Title"),
                            ),
                            TextField(
                              controller: _descriptionController,
                              decoration:
                                  const InputDecoration(labelText: "Place"),
                            ),
                            TextField(
                              controller: _quantityController,
                              decoration:
                                  const InputDecoration(labelText: "Quantity"),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            ElevatedButton(
                              onPressed: () => _pickImage(isFoodImage: true),
                              child: const Text("Select Food Image"),
                            ),
                            ElevatedButton(
                              onPressed: () => _pickImage(isFoodImage: false),
                              child: const Text("Select Confirmation Letter"),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: _createFoodDonation,
                          child: const Text("Create Donation"),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Text("Create New Food Donation"),
            ),
          ],
        ),
      ),
    );
  }
}
