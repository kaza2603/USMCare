import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart'; // For Firebase Storage
import 'package:cloud_firestore/cloud_firestore.dart'; // For Firestore
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart'; // For input formatters

class MoneyDonationScreen extends StatefulWidget {
  static const routeName = '/DonateMoneyUser';
  const MoneyDonationScreen({super.key});

  @override
  _DonateMoneyState createState() => _DonateMoneyState();
}

class _DonateMoneyState extends State<MoneyDonationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, String>> donations = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  XFile? _pickedImage;
  XFile? _pickedQrImage;
  XFile? _pickedConfirmationLetter;

  @override
  void initState() {
    super.initState();
    _fetchDonations();
  }

  Future<void> _fetchDonations() async {
    QuerySnapshot snapshot = await _firestore.collection("donations").get();
    List<Map<String, String>> donationsList = [];

    for (var doc in snapshot.docs) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      donationsList.add({
        "title": data["title"],
        "description": data["description"],
        "amount": data["amount"],
        "image": data["image"],
        "qrImage": data["qrImage"],
        "confirmationLetter": data["confirmationLetter"],
      });
    }

    setState(() {
      donations = donationsList;
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage =
        await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        _pickedImage = pickedImage;
      });
    }
  }

  Future<void> _pickQrImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedQrImage =
        await picker.pickImage(source: ImageSource.gallery);
    if (pickedQrImage != null) {
      setState(() {
        _pickedQrImage = pickedQrImage;
      });
    }
  }

  Future<void> _pickConfirmationLetter() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedConfirmationLetter =
        await picker.pickImage(source: ImageSource.gallery);
    if (pickedConfirmationLetter != null) {
      setState(() {
        _pickedConfirmationLetter = pickedConfirmationLetter;
      });
    }
  }

  Future<void> _uploadImages(
      File imageFile, File qrImageFile, File confirmationLetterFile) async {
    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('donations/${DateTime.now().millisecondsSinceEpoch}');
      await storageRef.putFile(imageFile);
      String imageUrl = await storageRef.getDownloadURL();

      final qrStorageRef = FirebaseStorage.instance
          .ref()
          .child('donations_qr/${DateTime.now().millisecondsSinceEpoch}');
      await qrStorageRef.putFile(qrImageFile);
      String qrImageUrl = await qrStorageRef.getDownloadURL();

      final confirmationLetterRef = FirebaseStorage.instance.ref().child(
          'confirmation_letters/${DateTime.now().millisecondsSinceEpoch}');
      await confirmationLetterRef.putFile(confirmationLetterFile);
      String confirmationLetterUrl =
          await confirmationLetterRef.getDownloadURL();

      _createDonation(imageUrl, qrImageUrl, confirmationLetterUrl);
    } catch (e) {
      print("Error uploading images: $e");
    }
  }

  void _createDonation(
      String imageUrl, String qrImageUrl, String confirmationLetterUrl) {
    if (_titleController.text.isNotEmpty &&
        _descriptionController.text.isNotEmpty &&
        _amountController.text.isNotEmpty &&
        int.tryParse(_amountController.text) != null) {
      final newDonation = {
        "image": imageUrl,
        "qrImage": qrImageUrl,
        "confirmationLetter": confirmationLetterUrl,
        "title": _titleController.text,
        "description": _descriptionController.text,
        "amount": _amountController.text,
      };

      _firestore.collection("donations").add(newDonation);

      setState(() {
        donations.add(newDonation);
      });

      _titleController.clear();
      _descriptionController.clear();
      _amountController.clear();
      Navigator.pop(context);
      _fetchDonations();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text("Donation List"),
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
              child: ListView.builder(
                itemCount: donations.length,
                itemBuilder: (context, index) {
                  var donation = donations[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      title: Text(
                        donation["title"]!,
                        style: const TextStyle(
                          fontSize:
                              20, // Set the desired font size for the title
                          fontWeight: FontWeight.bold, // Optional: Make it bold
                        ),
                      ),
                      subtitle: Text(
                        "Amount: RM ${donation["amount"]}",
                        style: const TextStyle(
                          fontSize:
                              15, // Set the desired font size for the subtitle
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DonationDetailPage(donation: donation),
                          ),
                        );
                      },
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
                      title: const Text("Create Donation"),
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
                              decoration: const InputDecoration(
                                  labelText: "Description"),
                            ),
                            TextField(
                              controller: _amountController,
                              decoration:
                                  const InputDecoration(labelText: "Amount"),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                            ),
                            ElevatedButton(
                              onPressed: _pickImage,
                              child: const Text("Select Image"),
                            ),
                            ElevatedButton(
                              onPressed: _pickQrImage,
                              child: const Text("Select QR Image"),
                            ),
                            ElevatedButton(
                              onPressed: _pickConfirmationLetter,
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
                          onPressed: () {
                            if (_pickedImage != null &&
                                _pickedQrImage != null &&
                                _pickedConfirmationLetter != null) {
                              _uploadImages(
                                  File(_pickedImage!.path),
                                  File(_pickedQrImage!.path),
                                  File(_pickedConfirmationLetter!.path));
                            }
                          },
                          child: const Text("Create Donation"),
                        ),
                      ],
                    );
                  },
                );
              },
              child: const Text("Create New Donation"),
            ),
          ],
        ),
      ),
    );
  }
}

class DonationDetailPage extends StatelessWidget {
  final Map<String, String> donation;

  const DonationDetailPage({super.key, required this.donation});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(donation["title"]!),
        backgroundColor: Colors.orangeAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            donation["image"] != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.network(
                      donation["image"]!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 400,
                    ),
                  )
                : const SizedBox.shrink(),
            const SizedBox(height: 20),
            Center(
              child: Text(
                donation["title"]!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Description: ${donation["description"]}",
              style: const TextStyle(fontSize: 16, color: Colors.black),
            ),
            const SizedBox(height: 20),
            Text(
              "Amount Needed: RM ${donation["amount"]}",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black),
            ),
            const SizedBox(height: 20),
            donation["qrImage"] != null
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DonationConfirmationPage(
                            qrImageUrl: donation["qrImage"]!,
                            donationTitle: donation["title"]!,
                          ),
                        ),
                      );
                    },
                    child: const Text("Donate Now"),
                  )
                : const SizedBox.shrink(),
            const SizedBox(height: 10),
            const SizedBox(height: 20),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class DonationConfirmationPage extends StatefulWidget {
  final String qrImageUrl;
  final String donationTitle;

  const DonationConfirmationPage({
    super.key,
    required this.qrImageUrl,
    required this.donationTitle,
  });

  @override
  _DonationConfirmationPageState createState() =>
      _DonationConfirmationPageState();
}

class _DonationConfirmationPageState extends State<DonationConfirmationPage> {
  final TextEditingController _amountController = TextEditingController();
  XFile? _pickedProofImage;
  bool _isSubmitting = false;

  Future<void> _pickProofImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedImage =
        await picker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        _pickedProofImage = pickedImage;
      });
    }
  }

  Future<void> _submitDonation() async {
    if (_amountController.text.isEmpty || _pickedProofImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Upload proof image to Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('donation_proofs/${DateTime.now().millisecondsSinceEpoch}');
      await storageRef.putFile(File(_pickedProofImage!.path));
      String proofImageUrl = await storageRef.getDownloadURL();

      // Store donation record in Firestore
      await FirebaseFirestore.instance.collection("donation_records").add({
        "donationTitle": widget.donationTitle,
        "amountDonated": _amountController.text,
        "proofImage": proofImageUrl,

        "timestamp": FieldValue.serverTimestamp(),
        "status": "pending", // Added status field for tracking
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Donation submitted successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting donation: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Donation'),
        backgroundColor: Colors.orangeAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Donation for: ${widget.donationTitle}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan QR Code to Make Payment:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.network(
                widget.qrImageUrl,
                height: 300,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount Donated (RM)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.paid),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickProofImage,
              icon: const Icon(Icons.upload_file),
              label: Text(_pickedProofImage == null
                  ? 'Upload Payment Proof'
                  : 'Change Payment Proof'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            if (_pickedProofImage != null) ...[
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_pickedProofImage!.path),
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitDonation,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Submit Donation',
                      style: TextStyle(fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class FullImageView extends StatelessWidget {
  final String imageUrl;
  final String title;

  const FullImageView({
    super.key,
    required this.imageUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Text('Error loading image'),
              );
            },
          ),
        ),
      ),
    );
  }
}
