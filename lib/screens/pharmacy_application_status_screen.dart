import 'package:flutter/material.dart';

import '../models/pharmacy_application.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'buyer_home_screen.dart';
import 'pharmacy_registration_screen.dart';

class PharmacyApplicationStatusScreen extends StatelessWidget {
  const PharmacyApplicationStatusScreen({
    super.key,
    required this.application,
  });

  final PharmacyApplication application;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PharmacyApplication?>(
      stream: FirestoreService().watchMyApplication(application.id),
      builder: (context, snapshot) {
        final current = snapshot.data ?? application;
        final status = current.status.toLowerCase();
        final approved = status == 'approved';
        final rejected = status == 'rejected';

        final Color statusColor = approved
            ? Colors.green.shade700
            : rejected
                ? Colors.red.shade700
                : Colors.orange.shade800;

        final IconData statusIcon = approved
            ? Icons.verified_rounded
            : rejected
                ? Icons.cancel_outlined
                : Icons.hourglass_top_rounded;

        final String heading = approved
            ? 'Pharmacy approved'
            : rejected
                ? 'Application rejected'
                : 'Application under review';

        final String message = approved
            ? 'Your pharmacy has been approved. You can now open the Pharmacy Owner dashboard.'
            : rejected
                ? 'Your application was not approved. Review your details and submit a new application.'
                : 'Your application has been received. The Distributor Admin will review it. This screen updates when the Admin changes your application status.';

        return Scaffold(
          appBar: AppBar(title: const Text('Pharmacy verification')),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Icon(statusIcon, color: statusColor, size: 46),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        heading,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: brandNavy,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: mutedText, height: 1.5),
                      ),
                      const SizedBox(height: 24),
                      Card(
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: appBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _Detail(label: 'Pharmacy', value: current.pharmacyName),
                              _Detail(label: 'Owner', value: current.ownerName),
                              _Detail(label: 'Mobile', value: current.phone),
                              _Detail(label: 'Area', value: current.area),
                              _Detail(label: 'Status', value: status.toUpperCase()),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (snapshot.hasError)
                        Text(
                          'Live status connection failed: ' + snapshot.error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      if (approved)
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: brandTeal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BuyerHomeScreen(
                                    application: current,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Continue to Pharmacy Dashboard'),
                          ),
                        )
                      else if (rejected)
                        SizedBox(
                          height: 52,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: brandTeal,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PharmacyRegistrationScreen(),
                                ),
                              );
                            },
                            child: const Text('Submit a New Application'),
                          ),
                        )
                      else
                        const Center(
                          child: Text(
                            'Keep this app session on this device to check your application status.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: mutedText, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: const TextStyle(color: mutedText, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: brandNavy,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
