import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'admin_login_screen.dart';
import 'buyer_home_screen.dart';
import 'delivery_screens.dart';
import 'pharmacy_registration_screen.dart';
import 'pharmacy_application_status_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _phoneController = TextEditingController(text: '01700000000');
  bool _isDelivery = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_phoneController.text.trim().length != 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter an 11-digit demo mobile number.'),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OtpScreen(
          isDelivery: _isDelivery,
          phoneNumber: _phoneController.text.trim(),
        ),
      ),
    );
  }

  void _openAdminLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
    );
  }

  void _openRegistration() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PharmacyRegistrationScreen(),
      ),
    );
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
                decoration: BoxDecoration(
                  color: brandMint,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.medication_rounded,
                  color: brandTeal,
                  size: 32,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Sign in',
                style: TextStyle(
                  color: brandNavy,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Access your PharmaBridge demo workspace.',
                style: TextStyle(color: mutedText, fontSize: 13),
              ),
              const SizedBox(height: 28),
              const Text(
                'ACCOUNT TYPE',
                style: TextStyle(
                  color: mutedText,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _RoleChoice(
                      title: 'Pharmacy buyer',
                      icon: Icons.storefront_outlined,
                      selected: !_isDelivery,
                      onTap: () => setState(() => _isDelivery = false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _RoleChoice(
                      title: 'Delivery agent',
                      icon: Icons.local_shipping_outlined,
                      selected: _isDelivery,
                      onTap: () => setState(() => _isDelivery = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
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
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: brandTeal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _continue,
                  child: const Text('Continue'),
                ),
              ),
              if (!_isDelivery) ...[
                const SizedBox(height: 20),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'New pharmacy? ',
                        style: TextStyle(color: mutedText, fontSize: 12),
                      ),
                      TextButton(
                        onPressed: _openRegistration,
                        child: const Text('Register here'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: _openAdminLogin,
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: const Text('Distributor Admin Login'),
                  style: TextButton.styleFrom(foregroundColor: brandTeal),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: brandMint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: brandTeal,
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Demo access',
                          style: TextStyle(
                            color: brandNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 7),
                    Text(
                      'No SMS is sent. Use test OTP 1234 on the next screen. No real account is created.',
                      style: TextStyle(
                        color: mutedText,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              const Center(
                child: Text(
                  'PharmaBridge BD · Academic Prototype',
                  style: TextStyle(color: mutedText, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    this.isDelivery = false,
    this.phoneNumber = '',
  });

  final bool isDelivery;
  final String phoneNumber;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeController = TextEditingController();
  bool _isVerifying = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_codeController.text.trim() != '1234') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Use the demo code 1234.')),
      );
      return;
    }
    if (_isVerifying) return;

    setState(() => _isVerifying = true);
    try {
      if (widget.isDelivery) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const DeliveryJobsScreen(),
          ),
          (route) => false,
        );
        return;
      }

      // The preset sample number is reserved for the local demo buyer.
      // Registered owners use the Firebase anonymous session created at signup.
      if (widget.phoneNumber == '01700000000') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const BuyerHomeScreen(),
          ),
        );
        return;
      }

      final service = FirestoreService();
      await service.ensureOwnerSession();
      final application = await service.getMyApplication();

      if (application == null) {
        throw StateError(
          'No pharmacy registration was found for this device. Please register your pharmacy first.',
        );
      }

      if (application.phone != widget.phoneNumber) {
        throw StateError(
          'This device session is linked to a different registered mobile number.',
        );
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              PharmacyApplicationStatusScreen(application: application),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Bad state: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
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
              Text(
                widget.isDelivery
                    ? 'Delivery agent verification'
                    : 'Enter verification code',
                style: const TextStyle(
                  color: brandNavy,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter the 4-digit demo code. No SMS is sent.',
                style: TextStyle(color: mutedText, fontSize: 13),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: '1234',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: brandTeal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isVerifying ? null : _verify,
                  child: _isVerifying
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Verify & continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? brandMint : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? brandTeal : appBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? brandTeal : mutedText, size: 22),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected ? brandNavy : mutedText,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
