import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pharmacy_application.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _applications =>
      _db.collection('pharmacyApplications');

  // The academic owner identity is tied to Firebase Anonymous Auth on this
  // app installation. This does not prove ownership of a phone number.
  Future<User> ensureOwnerSession() async {
    var user = _auth.currentUser;
    if (user == null) {
      user = (await _auth.signInAnonymously()).user;
    }

    if (user == null || !user.isAnonymous) {
      throw StateError(
        'Sign out of the Admin account before opening a Pharmacy Owner session.',
      );
    }
    return user;
  }

  Future<void> submitApplication({
    required String pharmacyName,
    required String ownerName,
    required String phone,
    required String drugLicense,
    required String tradeLicense,
    required String area,
    required String address,
  }) async {
    final user = await ensureOwnerSession();

    // Allow a fresh application after rejection, but prevent duplicate
    // pending or approved applications for this anonymous owner session.
    final existing = await _applications
        .where('ownerUid', isEqualTo: user.uid)
        .get();

    final hasActiveApplication = existing.docs.any((doc) {
      final status = doc.data()['status'];
      return status == 'pending' || status == 'approved';
    });

    if (hasActiveApplication) {
      throw StateError(
        'This pharmacy already has a pending or approved application.',
      );
    }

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

  Future<PharmacyApplication?> getMyApplication() async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) return null;

    final snapshot = await _applications
        .where('ownerUid', isEqualTo: user.uid)
        .get();
    if (snapshot.docs.isEmpty) return null;

    final applications = snapshot.docs
        .map((doc) => PharmacyApplication.fromMap(doc.id, doc.data()))
        .toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));

    return applications.first;
  }

  Stream<PharmacyApplication?> watchMyApplication(String applicationId) {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) return Stream.value(null);

    return _applications.doc(applicationId).snapshots().map((doc) {
      if (!doc.exists) return null;
      final data = doc.data();
      if (data == null || data['ownerUid'] != user.uid) return null;
      return PharmacyApplication.fromMap(doc.id, data);
    });
  }

  Future<bool> isCurrentUserAdmin() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) return false;

    final adminDoc = await _db.collection('admins').doc(user.uid).get();
    return adminDoc.exists && adminDoc.data()?['role'] == 'admin';
  }

  Stream<List<PharmacyApplication>> getApplications() {
    return _applications
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PharmacyApplication.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> updateApplicationStatus(String id, String status) async {
    if (!['approved', 'rejected'].contains(status)) {
      throw ArgumentError('Invalid application status.');
    }
    if (!await isCurrentUserAdmin()) {
      throw StateError('Only an authorized Distributor Admin can update status.');
    }

    await _applications.doc(id).update({'status': status});
  }
}
