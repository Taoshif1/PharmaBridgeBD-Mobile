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
      user = (await _auth.signInAnonymously()).user;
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
    if (user == null || user.isAnonymous) return false;
    final doc = await _db.collection('admins').doc(user.uid).get();
    return doc.exists && doc.data()?['role'] == 'admin';
  }

  Stream<List<PharmacyApplication>> getApplications() =>
      _applications.orderBy('submittedAt', descending: true).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => PharmacyApplication.fromMap(doc.id, doc.data()))
            .toList(),
      );

  Future<void> updateApplicationStatus(String id, String status) async {
    if (!['approved', 'rejected'].contains(status)) {
      throw ArgumentError('Invalid application status.');
    }
    await _applications.doc(id).update({'status': status});
  }

  Future<PharmacyApplication?> getApplicationByPhone(String phone) async {
    final snapshot = await _applications
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return PharmacyApplication.fromMap(doc.id, doc.data());
  }
}
