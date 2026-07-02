import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../root_screen.dart';
import '../inner_screens/checkout_screen.dart';

class MFAScreenCart extends StatefulWidget {
  static const routeName = '/MFAScreen';

  const MFAScreenCart({super.key});

  @override
  State<MFAScreenCart> createState() => _MFAScreenState();
}

class _MFAScreenState extends State<MFAScreenCart> {
  String _otp = ""; // Stores the OTP entered by the user

  // Dummy OTP options (any of these is valid)
  final List<String> _validOtps = ["291020", "234657", "171103"];

  void _verifyOTP() {
    if (_validOtps.contains(_otp)) {
      Navigator.pushReplacementNamed(context, CheckoutScreen.routeName);
      Fluttertoast.showToast(msg: "OTP Verified Successfully!");
    } else {
      Fluttertoast.showToast(msg: "Invalid OTP. Try Again!");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verify Your Identity"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Enter the 6-digit code sent to your email",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            PinCodeTextField(
              appContext: context,
              length: 6, // Number of OTP digits
              keyboardType: TextInputType.number,
              animationType: AnimationType.fade,
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                borderRadius: BorderRadius.circular(8),
                fieldHeight: 50,
                fieldWidth: 40,
                activeColor: Colors.blue,
                inactiveColor: Colors.grey,
                selectedColor: Colors.black,
              ),
              onChanged: (value) {
                setState(() {
                  _otp = value;
                });
              },
              onCompleted: (value) {
                _otp = value; // Update OTP when completed
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _verifyOTP,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Verify",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
