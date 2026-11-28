import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PharmacyRegistrationScreen extends StatefulWidget {
  const PharmacyRegistrationScreen({super.key});

  @override
  State<PharmacyRegistrationScreen> createState() =>
      _PharmacyRegistrationScreenState();
}

class _PharmacyRegistrationScreenState
    extends State<PharmacyRegistrationScreen> {
  final _pharmacyController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _drugLicenseController = TextEditingController();
  final _tradeLicenseController = TextEditingController();
  final _areaController = TextEditingController();
  final _addressController = TextEditingController();

  int _step = 0;
  bool _submitted = false;

  @override
  void dispose() {
    _pharmacyController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _drugLicenseController.dispose();
    _tradeLicenseController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  bool _validateStep() {
    switch (_step) {
      case 0:
        if (_pharmacyController.text.trim().isEmpty ||
            _ownerController.text.trim().isEmpty ||
            _phoneController.text.trim().length < 11) {
          _showMessage('Enter pharmacy name, owner and an 11-digit number.');
          return false;
        }
        break;
      case 1:
        if (_drugLicenseController.text.trim().isEmpty ||
            _tradeLicenseController.text.trim().isEmpty) {
          _showMessage('Enter both demo licence numbers.');
          return false;
        }
        break;
      case 2:
        if (_areaController.text.trim().isEmpty ||
            _addressController.text.trim().isEmpty) {
          _showMessage('Enter the area and shop address.');
          return false;
        }
        break;
    }

    return true;
  }

  void _continue() {
    if (!_validateStep()) return;
    setState(() => _step += 1);
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    int? maxLength,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(color: mutedText, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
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

  Widget _stepContent() {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Business information',
              style: TextStyle(
                color: brandNavy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _field(
              label: 'Pharmacy name',
              controller: _pharmacyController,
              hint: 'e.g. Demo Shapla Pharmacy',
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Owner / manager name',
              controller: _ownerController,
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Mobile number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              hint: '01XXXXXXXXX',
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Licence information',
              style: TextStyle(
                color: brandNavy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Use fictional values for this academic prototype.',
              style: TextStyle(color: mutedText, fontSize: 12),
            ),
            const SizedBox(height: 16),
            _field(
              label: 'Drug licence number (demo)',
              controller: _drugLicenseController,
              hint: 'DEMO-DL-00000',
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Trade licence number (demo)',
              controller: _tradeLicenseController,
              hint: 'DEMO-TL-00000',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: brandTeal),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Document upload is disabled. Do not enter or upload real business documents.',
                      style: TextStyle(
                        color: brandNavy,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shop location',
              style: TextStyle(
                color: brandNavy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _field(
              label: 'Area / thana',
              controller: _areaController,
              hint: 'e.g. Mirpur, Dhaka',
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Shop address (demo)',
              controller: _addressController,
              hint: 'Fictional address for demonstration',
            ),
            const SizedBox(height: 16),
            Container(
              height: 116,
              width: double.infinity,
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_on_outlined, color: brandTeal, size: 30),
                  SizedBox(height: 6),
                  Text(
                    'Map pin preview',
                    style: TextStyle(
                      color: brandNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Map integration is not connected',
                    style: TextStyle(color: mutedText, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Review application',
              style: TextStyle(
                color: brandNavy,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check the information before submitting your demo application.',
              style: TextStyle(color: mutedText, fontSize: 12),
            ),
            const SizedBox(height: 18),
            _reviewCard('Business', [
              _reviewRow('Pharmacy', _pharmacyController.text),
              _reviewRow('Owner', _ownerController.text),
              _reviewRow('Mobile', _phoneController.text),
            ]),
            const SizedBox(height: 12),
            _reviewCard('Licences', [
              _reviewRow('Drug licence', _drugLicenseController.text),
              _reviewRow('Trade licence', _tradeLicenseController.text),
            ]),
            const SizedBox(height: 12),
            _reviewCard('Location', [
              _reviewRow('Area', _areaController.text),
              _reviewRow('Address', _addressController.text),
            ]),
            const SizedBox(height: 12),
            const Text(
              'A distributor admin would verify this information before ordering is enabled. This prototype does not perform real verification.',
              style: TextStyle(color: mutedText, fontSize: 11, height: 1.4),
            ),
          ],
        );
    }
  }

  Widget _reviewCard(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: brandNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...rows,
        ],
      ),
    );
  }

  Widget _timelineRow(String title, bool complete) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle : Icons.radio_button_unchecked,
            color: complete ? brandTeal : mutedText,
            size: 21,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: complete ? brandNavy : mutedText,
              fontSize: 13,
              fontWeight: complete ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              height: 76,
              width: 76,
              decoration: const BoxDecoration(
                color: brandMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                size: 36,
                color: brandTeal,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Verification pending',
              style: TextStyle(
                color: brandNavy,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your demo pharmacy application has been submitted for review. Ordering remains unavailable until an administrator approves the account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText, height: 1.5),
            ),
            const SizedBox(height: 26),
            _timelineRow('Application submitted', true),
            _timelineRow('Licence review', false),
            _timelineRow('Account activation', false),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_submitted ? 'Application status' : 'Register pharmacy'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (!_submitted && _step > 0) {
              setState(() => _step -= 1);
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: _submitted
            ? _pendingView()
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'STEP ${_step + 1} OF 4',
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                            const Text(
                              'DEMO APPLICATION',
                              style: TextStyle(
                                color: brandTeal,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: (_step + 1) / 4,
                            minHeight: 5,
                            color: brandTeal,
                            backgroundColor: brandMint,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: _stepContent(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: brandTeal,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (_step < 3) {
                            _continue();
                          } else {
                            setState(() => _submitted = true);
                          }
                        },
                        child: Text(
                          _step < 3 ? 'Continue' : 'Submit application',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
