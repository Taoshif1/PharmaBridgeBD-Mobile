import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'admin_login_screen.dart';
import 'buyer_home_screen.dart';
import 'pharmacy_registration_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phoneController = TextEditingController(text: '01700000000');

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _continue() {
    final phone = _phoneController.text.trim();
    if (!RegExp(r'^01\d{9}$').hasMatch(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 11-digit demo mobile number.')),
      );
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => const OtpScreen()));
  }

  void _openRegistration() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PharmacyRegistrationScreen()));
  }

  void _openAdminLogin() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminLoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(color: brandMint, borderRadius: BorderRadius.circular(17)),
                child: const Icon(Icons.medication_rounded, color: brandTeal, size: 32),
              ),
              const SizedBox(height: 28),
              const Text('Sign in', style: TextStyle(color: brandNavy, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Access your PharmaBridge pharmacy workspace.', style: TextStyle(color: mutedText, fontSize: 13)),
              const SizedBox(height: 28),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 11,
                decoration: const InputDecoration(labelText: 'Mobile number', prefixIcon: Icon(Icons.phone_android), counterText: ''),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: brandTeal, foregroundColor: Colors.white),
                  onPressed: _continue,
                  child: const Text('Continue'),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('New pharmacy? ', style: TextStyle(color: mutedText, fontSize: 12)),
                    TextButton(onPressed: _openRegistration, child: const Text('Register here')),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: brandMint, borderRadius: BorderRadius.circular(15)),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.info_outline, color: brandTeal, size: 19),
                      SizedBox(width: 8),
                      Text('Demo access', style: TextStyle(color: brandNavy, fontWeight: FontWeight.bold, fontSize: 12)),
                    ]),
                    SizedBox(height: 7),
                    Text('No SMS is sent. Use test OTP 1234 on the next screen.', style: TextStyle(color: mutedText, fontSize: 11, height: 1.4)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _openAdminLogin,
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text('Distributor Admin Login'),
                  style: OutlinedButton.styleFrom(foregroundColor: brandTeal, side: const BorderSide(color: brandTeal), padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
              const SizedBox(height: 26),
              const Center(child: Text('PharmaBridge BD · Academic Prototype', style: TextStyle(color: mutedText, fontSize: 10))),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    if (_codeController.text.trim() != '1234') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Use the demo code 1234.')));
      return;
    }
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const BuyerHomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify number')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text('Enter verification code', style: TextStyle(color: brandNavy, fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Enter the 4-digit demo code. No SMS is sent.', style: TextStyle(color: mutedText, fontSize: 13)),
              const SizedBox(height: 24),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(hintText: '1234', counterText: ''),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: brandTeal, foregroundColor: Colors.white),
                  onPressed: _verify,
                  child: const Text('Verify & continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
