import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pharmacy_application.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _applications =>
      _db.collection('pharmacyApplications');

  // Save a new pharmacy application.
  Future<void> submitApplication({
    required String pharmacyName,
    required String ownerName,
    required String phone,
    required String drugLicense,
    required String tradeLicense,
    required String area,
    required String address,
  }) async {
    // 1. Get or create the anonymous user session BEFORE building the object
    User? user = _auth.currentUser;

    if (user == null) {
      final credential = await _auth.signInAnonymously();
      user = credential.user;
    }

    if (user == null) {
      throw Exception('Unable to create owner session.');
    }

    // 2. Pass user.uid into the PharmacyApplication constructor
    final application = PharmacyApplication(
      id: '',
      ownerUid: user.uid,
      pharmacyName: pharmacyName,
      ownerName: ownerName,
      phone: phone,
      drugLicense: drugLicense,
      tradeLicense: tradeLicense,
      area: area,
      address: address,
      status: 'pending',
      submittedAt: DateTime.now(),
    );

    await _applications.add(application.toMap());
  }

  // Get all pharmacy applications.
  Stream<List<PharmacyApplication>> getApplications() {
    return _applications
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return PharmacyApplication.fromMap(doc.id, doc.data());
          }).toList();
        });
  }

  // Update application status.
  Future<void> updateApplicationStatus(
    String applicationId,
    String status,
  ) async {
    if (!['pending', 'approved', 'rejected'].contains(status)) {
      throw ArgumentError('Invalid application status.');
    }

    await _applications.doc(applicationId).update({'status': status});
  }

  // Find an application using the pharmacy owner's phone number.
  Future<PharmacyApplication?> getApplicationByPhone(String phone) async {
    final snapshot = await _applications
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    final doc = snapshot.docs.first;

    return PharmacyApplication.fromMap(doc.id, doc.data());
  }
}
