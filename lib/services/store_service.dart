import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/medicine.dart';

class StoreService {
  StoreService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _medicines =>
      _db.collection('medicines');
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('orders');

  Future<void> ensureBuyerSession() async {
    final current = _auth.currentUser;
    if (current == null) {
      await _auth.signInAnonymously();
    } else if (!current.isAnonymous) {
      throw StateError('Sign out of Admin before entering the Buyer account.');
    }
  }

  Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) return false;
    final doc = await _db.collection('admins').doc(user.uid).get();
    return doc.exists && doc.data()?['role'] == 'admin';
  }

  Stream<List<Medicine>> watchCatalogue() {
    return _medicines.where('active', isEqualTo: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Medicine.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        );
  }

  Stream<List<Medicine>> watchAllMedicines() {
    return _medicines.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Medicine.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        );
  }

  Future<void> saveMedicine({
    String? id,
    required Medicine medicine,
  }) async {
    if (!await isAdmin()) throw StateError('Admin access is required.');
    final data = medicine.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    if (id == null) {
      await _medicines.add(data);
    } else {
      data.remove('createdAt');
      await _medicines.doc(id).update(data);
    }
  }

  Future<void> deleteMedicine(String id) async {
    if (!await isAdmin()) throw StateError('Admin access is required.');
    await _medicines.doc(id).update({
      'active': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> placeOrder({
    required Map<String, int> quantities,
    required List<Medicine> catalogue,
    required String name,
    required String phone,
    required String address,
    required bool prescriptionUploaded,
  }) async {
    await ensureBuyerSession();
    if (quantities.isEmpty) throw StateError('Your cart is empty.');

    final buyer = _auth.currentUser!;
    final byId = {for (final medicine in catalogue) medicine.id: medicine};
    final items = <Map<String, dynamic>>[];
    var total = 0.0;

    for (final entry in quantities.entries) {
      final medicine = byId[entry.key];
      if (medicine == null || !medicine.active) {
        throw StateError('A cart item is no longer available. Refresh your cart.');
      }
      if (entry.value < 1 || entry.value > medicine.stock) {
        throw StateError('Insufficient stock for ${medicine.name}.');
      }
      if (medicine.prescriptionRequired && !prescriptionUploaded) {
        throw StateError('A prescription is required for ${medicine.name}.');
      }
      final lineTotal = medicine.price * entry.value;
      total += lineTotal;
      items.add({
        'medicineId': medicine.id,
        'name': medicine.name,
        'strength': medicine.strength,
        'unitPrice': medicine.price,
        'quantity': entry.value,
        'lineTotal': lineTotal,
      });
    }

    final order = _orders.doc();
    final batch = _db.batch();
    batch.set(order, {
      'buyerUid': buyer.uid,
      'buyerName': name.trim(),
      'buyerPhone': phone.trim(),
      'deliveryAddress': address.trim(),
      'items': items,
      'total': total,
      'status': 'placed',
      'prescriptionUploaded': prescriptionUploaded,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Stream<List<Map<String, dynamic>>> watchBuyerOrders() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return _orders.where('buyerUid', isEqualTo: uid).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => {
                'id': doc.id,
                ...doc.data(),
              }).toList()
            ..sort((a, b) {
              final aa = a['createdAt'] as Timestamp?;
              final bb = b['createdAt'] as Timestamp?;
              return (bb?.millisecondsSinceEpoch ?? 0)
                  .compareTo(aa?.millisecondsSinceEpoch ?? 0);
            }),
        );
  }

  Stream<List<Map<String, dynamic>>> watchAllOrders() {
    return _orders.snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => {
                'id': doc.id,
                ...doc.data(),
              }).toList()
            ..sort((a, b) {
              final aa = a['createdAt'] as Timestamp?;
              final bb = b['createdAt'] as Timestamp?;
              return (bb?.millisecondsSinceEpoch ?? 0)
                  .compareTo(aa?.millisecondsSinceEpoch ?? 0);
            }),
        );
  }

  Future<void> updateOrderStatus(String id, String status) async {
    const allowed = ['confirmed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled'];
    if (!allowed.contains(status)) throw ArgumentError('Invalid order status.');
    if (!await isAdmin()) throw StateError('Admin access is required.');
    await _orders.doc(id).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
