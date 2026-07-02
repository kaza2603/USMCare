import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

class DonateMoney extends StatefulWidget {
  static const routeName = '/DonateMoney';

  const DonateMoney({super.key});

  @override
  _DonateMoneyState createState() => _DonateMoneyState();
}

class _DonateMoneyState extends State<DonateMoney> {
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
                      title: Text(donation["title"]!),
                      subtitle: Text("Amount: ${donation["amount"]}"),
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

  Future<void> _deleteDonation(BuildContext context) async {
    try {
      // Deleting from "donations" collection
      final QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("donations")
          .where("title", isEqualTo: donation["title"])
          .where("description", isEqualTo: donation["description"])
          .where("amount", isEqualTo: donation["amount"])
          .where("image", isEqualTo: donation["image"])
          .where("qrImage", isEqualTo: donation["qrImage"])
          .where("confirmationLetter",
              isEqualTo: donation["confirmationLetter"])
          .get();

      for (var doc in snapshot.docs) {
        if (donation["image"] != null) {
          await FirebaseStorage.instance
              .refFromURL(donation["image"]!)
              .delete();
        }
        if (donation["qrImage"] != null) {
          await FirebaseStorage.instance
              .refFromURL(donation["qrImage"]!)
              .delete();
        }
        if (donation["confirmationLetter"] != null) {
          await FirebaseStorage.instance
              .refFromURL(donation["confirmationLetter"]!)
              .delete();
        }
        await doc.reference.delete();
      }

      // Deleting from "donation_records" collection
      final QuerySnapshot recordSnapshot = await FirebaseFirestore.instance
          .collection("donation_records")
          .where("donationTitle", isEqualTo: donation["title"])
          .get();

      for (var recordDoc in recordSnapshot.docs) {
        final recordData = recordDoc.data() as Map<String, dynamic>;

        // Delete proofImage from Firebase Storage if it exists
        if (recordData["proofImage"] != null) {
          await FirebaseStorage.instance
              .refFromURL(recordData["proofImage"]!)
              .delete();
        }

        // Delete the record document
        await recordDoc.reference.delete();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Donation deleted successfully")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting donation: $e")),
      );
    }
  }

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
            donation["confirmationLetter"] != null
                ? ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FullImageView(
                            imageUrl: donation["confirmationLetter"]!,
                            title: "Confirmation Letter",
                          ),
                        ),
                      );
                    },
                    child: const Text("View Confirmation Letter"),
                  )
                : const SizedBox.shrink(),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DonationHistoryPage(
                      donationTitle: donation["title"]!,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text("View Donation History"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _deleteDonation(context),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text("Delete Donation"),
            ),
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

class DonationHistoryPage extends StatelessWidget {
  final String donationTitle;

  const DonationHistoryPage({
    super.key,
    required this.donationTitle,
  });

  Future<num> calculateTotalDonations(List<DocumentSnapshot> donations) {
    num total = 0;
    for (var donation in donations) {
      total += num.parse(donation['amountDonated'].toString());
    }
    return Future.value(total);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Donation History'),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'History for: $donationTitle',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('donation_records')
                  .where('donationTitle', isEqualTo: donationTitle)
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No donations yet'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var donation = snapshot.data!.docs[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ExpansionTile(
                        title: Text('RM ${donation['amountDonated']}'),
                        subtitle: Text(
                          'Date: ${(donation['timestamp'] as Timestamp).toDate().toString().split('.')[0]}',
                        ),
                        children: [
                          Container(
                            height: 300,
                            padding: const EdgeInsets.all(8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                donation['proofImage'],
                                fit: BoxFit.contain,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: CircularProgressIndicator(
                                      value:
                                          loadingProgress.expectedTotalBytes !=
                                                  null
                                              ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                              : null,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('donation_records')
                  .where('donationTitle', isEqualTo: donationTitle)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Calculating total...');
                }

                return FutureBuilder<num>(
                  future: calculateTotalDonations(snapshot.data!.docs),
                  builder: (context, totalSnapshot) {
                    if (!totalSnapshot.hasData) {
                      return const CircularProgressIndicator();
                    }

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Donations:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'RM ${totalSnapshot.data}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
