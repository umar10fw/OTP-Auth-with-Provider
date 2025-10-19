import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'homescreen.dart';

class PhoneAuthScreen extends StatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  State<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends State<PhoneAuthScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  String verificationId = "";
  bool otpSent = false;

  // Step 1: Send OTP
  Future<void> sendOTP() async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneController.text,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
        // Navigator.pushReplacement(
        //     context, MaterialPageRoute(builder: (_) => const JsonScreen()));
      },
      verificationFailed: (FirebaseAuthException e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: ${e.message}")));
      },
      codeSent: (String verId, int? resendToken) {
        setState(() {
          verificationId = verId;
          otpSent = true;
        });
      },
      codeAutoRetrievalTimeout: (String verId) {
        verificationId = verId;
      },
    );
  }

  // Step 2: Verify OTP
  Future<void> verifyOTP() async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId, smsCode: otpController.text);
    await _auth.signInWithCredential(credential);
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const Homescreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Firebase Phone Auth")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (!otpSent) ...[
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                    labelText: "Enter Phone Number (+92xxxxxxxxxx)"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: sendOTP, child: const Text("Send OTP")),
            ] else ...[
              TextField(
                controller: otpController,
                decoration:
                const InputDecoration(labelText: "Enter OTP Code"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: verifyOTP, child: const Text("Verify OTP")),
            ],
          ],
        ),
      ),
    );
  }
}
