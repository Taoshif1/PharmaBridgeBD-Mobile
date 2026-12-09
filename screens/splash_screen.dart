import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Open the sign-in screen after the short intro.
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const SignInScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [brandNavy, Color(0xFF20515B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: brandMint,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: const Icon(
                  Icons.medication_rounded,
                  color: brandTeal,
                  size: 48,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'PharmaBridge BD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'B2B pharmacy ordering, simplified',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.only(bottom: 28),
                child: Text(
                  'ACADEMIC PROTOTYPE · SYNTHETIC TRAINING DATA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
