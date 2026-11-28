import 'package:flutter/material.dart';

// PharmaBridge brand colors
const Color kBrandNavy = Color(0xFF142A3A);
const Color kBrandTeal = Color(0xFF0E817B);
const Color kBrandMint = Color(0xFFDDF3F0);
const Color kCanvas = Color(0xFFF5F8F9);
const Color kMutedText = Color(0xFF637782);

// 1. Application entry point
void main() {
  runApp(const PharmaBridgeApp());
}

// 2. Root widget of our application
class PharmaBridgeApp extends StatelessWidget {
  const PharmaBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PharmaBridge BD',
      debugShowCheckedModeBanner: false,

      // App-wide design settings
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kBrandTeal),
        scaffoldBackgroundColor: kCanvas,
      ),

      // First screen shown when the app opens
      home: const SplashScreen(),
    );
  }
}

// 3. PharmaBridge splash screen
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              // App logo container
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: kBrandMint,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.medical_services_rounded,
                  size: 58,
                  color: kBrandTeal,
                ),
              ),

              const SizedBox(height: 28),

              // App name
              const Text(
                'PharmaBridge BD',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: kBrandNavy,
                  letterSpacing: -0.6,
                ),
              ),

              const SizedBox(height: 12),

              // App tagline
              const Text(
                'A smarter supply network for pharmacies.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: kMutedText, height: 1.5),
              ),

              const Spacer(flex: 2),

              // Brand category at the bottom
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.hub_rounded, size: 18, color: kBrandTeal),
                  SizedBox(width: 10),
                  Text(
                    'PHARMACY BUSINESS NETWORK',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.3,
                      color: kBrandNavy,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
