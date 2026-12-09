import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pharmacy_application.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _applications =>
      _db.collection('pharmacyApplications');

  Future<void> submitApplication({
    required String pharmacyName,
    required String ownerName,
    required String phone,
    required String drugLicense,
    required String tradeLicense,
    required String area,
    required String address,
  }) async {
    User? user = _auth.currentUser;
    if (user == null) {
      final credential = await _auth.signInAnonymously();
      user = credential.user;
    }
    if (user == null) throw Exception('Unable to create owner session.');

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

  Future<bool> isCurrentUserAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final adminDocument = await _db.collection('admins').doc(user.uid).get();
    return adminDocument.exists && adminDocument.data()?['role'] == 'admin';
  }

  Stream<List<PharmacyApplication>> getApplications() {
    return _applications
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PharmacyApplication.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> updateApplicationStatus(String applicationId, String status) async {
    if (!['approved', 'rejected'].contains(status)) {
      throw ArgumentError('Only approve or reject actions are allowed.');
    }
    if (!await isCurrentUserAdmin()) {
      throw StateError('Only a registered Admin can update applications.');
    }
    await _applications.doc(applicationId).update({'status': status});
  }

  Future<PharmacyApplication?> getApplicationByPhone(String phone) async {
    final snapshot = await _applications.where('phone', isEqualTo: phone).limit(1).get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return PharmacyApplication.fromMap(doc.id, doc.data());
  }
}
