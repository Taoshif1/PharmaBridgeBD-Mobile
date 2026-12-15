import 'package:flutter/material.dart';

import '../services/store_service.dart';
import '../theme/app_theme.dart';
import 'admin_login_screen.dart';
import 'buyer_home_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phoneController = TextEditingController(text: '01700000000');
  final _codeController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _openBuyer() async {
    if (!RegExp(r'^[0-9]{11}$').hasMatch(_phoneController.text.trim())) {
      _message('Enter an 11-digit numeric demo mobile number.');
      return;
    }
    if (_codeController.text.trim() != '1234') {
      _message('Use demo OTP 1234.');
      return;
    }
    setState(() => _loading = true);
    try {
      await StoreService().ensureBuyerSession();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BuyerHomeScreen()),
      );
    } catch (error) {
      if (mounted) {
        _message(error.toString().replaceFirst('Bad state: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  void _openAdminLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: brandMint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.medication_rounded, color: brandTeal, size: 36),
                  ),
                  const SizedBox(height: 28),
                  const Text('PharmaBridge BD',
                      style: TextStyle(color: brandNavy, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Order medicines online with confidence.',
                      style: TextStyle(color: mutedText, fontSize: 13)),
                  const SizedBox(height: 28),
                  const Text('BUYER SIGN IN',
                      style: TextStyle(color: mutedText, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 11,
                    decoration: const InputDecoration(
                      labelText: 'Mobile number',
                      prefixIcon: Icon(Icons.phone_android),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: const InputDecoration(
                      labelText: 'Demo OTP (1234)',
                      prefixIcon: Icon(Icons.lock_outline),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _loading ? null : _openBuyer,
                      style: FilledButton.styleFrom(backgroundColor: brandTeal, foregroundColor: Colors.white),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Continue as Buyer'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _openAdminLogin,
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Admin Login'),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Academic prototype. Buyer access uses anonymous Firebase authentication and a demo OTP; no SMS is sent.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: mutedText, fontSize: 11, height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
