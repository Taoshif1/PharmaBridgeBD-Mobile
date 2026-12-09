import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/firestore_service.dart';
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

  bool _isSubmitting = false;
  bool _submitted = false;

  int _step = 0;

  // --------------------------------------------------
  // FIRESTORE SUBMISSION
  // --------------------------------------------------

  Future<void> _submitApplication() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await FirestoreService().submitApplication(
        pharmacyName: _pharmacyController.text.trim(),
        ownerName: _ownerController.text.trim(),
        phone: _phoneController.text.trim(),
        drugLicense: _drugLicenseController.text.trim(),
        tradeLicense: _tradeLicenseController.text.trim(),
        area: _areaController.text.trim(),
        address: _addressController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application submission failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // DISPOSE CONTROLLERS
  // --------------------------------------------------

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

  // --------------------------------------------------
  // VALIDATION
  // --------------------------------------------------

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  bool _validateStep() {
    switch (_step) {
      case 0:
        final phone = _phoneController.text.trim();

        if (_pharmacyController.text.trim().isEmpty ||
            _ownerController.text.trim().isEmpty ||
            !RegExp(r'^01\d{9}$').hasMatch(phone)) {
          _showMessage(
            'Enter pharmacy name, owner name and a valid 11-digit mobile number.',
          );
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

    setState(() {
      _step++;
    });
  }

  void _goBack() {
    if (_step > 0) {
      setState(() {
        _step--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  // --------------------------------------------------
  // REUSABLE INPUT FIELD
  // --------------------------------------------------

  Widget _field({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // --------------------------------------------------
  // REVIEW ROW
  // --------------------------------------------------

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

  Widget _reviewCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brandMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: brandNavy,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  // --------------------------------------------------
  // STEP CONTENT
  // --------------------------------------------------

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
            _field(label: 'Owner / manager name', controller: _ownerController),
            const SizedBox(height: 14),
            _field(
              label: 'Mobile number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              hint: '01XXXXXXXXX',
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
            _reviewCard('Business information', [
              _reviewRow('Pharmacy', _pharmacyController.text),
              _reviewRow('Owner', _ownerController.text),
              _reviewRow('Mobile', _phoneController.text),
            ]),
            _reviewCard('Licence information', [
              _reviewRow('Drug licence', _drugLicenseController.text),
              _reviewRow('Trade licence', _tradeLicenseController.text),
            ]),
            _reviewCard('Shop location', [
              _reviewRow('Area', _areaController.text),
              _reviewRow('Address', _addressController.text),
            ]),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: brandTeal),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'After submission, your application will remain pending until the Admin reviews it.',
                      style: TextStyle(color: brandNavy, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }

  // --------------------------------------------------
  // SUBMISSION SUCCESS SCREEN
  // --------------------------------------------------

  Widget _successContent() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 90,
              width: 90,
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Icon(
                Icons.hourglass_top_rounded,
                color: brandTeal,
                size: 45,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Application submitted!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: brandNavy,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your pharmacy registration has been saved successfully. Please wait while the Admin reviews your application.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                'STATUS: PENDING',
                style: TextStyle(color: brandTeal, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to sign in'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: brandNavy,
        title: Text(
          _submitted ? 'Registration status' : 'Pharmacy registration',
          style: const TextStyle(color: brandNavy, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isSubmitting ? null : _goBack,
        ),
      ),
      body: SafeArea(
        child: _submitted
            ? _successContent()
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${_step + 1} of 4',
                          style: const TextStyle(
                            color: brandTeal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: (_step + 1) / 4,
                            minHeight: 7,
                            backgroundColor: brandMint,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              brandTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: _stepContent(),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        if (_step > 0)
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSubmitting ? null : _goBack,
                              child: const Text('Back'),
                            ),
                          ),
                        if (_step > 0) const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: _isSubmitting
                                ? null
                                : () {
                                    if (_step < 3) {
                                      _continue();
                                    } else {
                                      _submitApplication();
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brandTeal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                                : Text(
                                    _step < 3
                                        ? 'Continue'
                                        : 'Submit application',
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
