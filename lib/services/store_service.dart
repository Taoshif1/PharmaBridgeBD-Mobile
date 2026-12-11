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
  CollectionReference<Map<String, dynamic>> get _carts =>
      _db.collection('carts');

  Stream<Map<String, int>> watchBuyerCart() {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      return Stream.value(const <String, int>{});
    }

    return _carts.doc(user.uid).snapshots().map((snapshot) {
      final rawItems = snapshot.data()?['items'];
      if (rawItems is! Map) return <String, int>{};
      return rawItems.map<String, int>(
        (key, value) => MapEntry(key.toString(), (value as num).toInt()),
      );
    });
  }

  Future<void> saveBuyerCart(Map<String, int> items) async {
    await ensureBuyerSession();
    final user = _auth.currentUser!;
    await _carts.doc(user.uid).set({
      'buyerUid': user.uid,
      'items': items,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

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
    if (id == null) {
      data['createdAt'] = FieldValue.serverTimestamp();
      await _medicines.add(data);
    } else {
      await _medicines.doc(id).update(data);
    }
  }

  Future<void> setMedicineActive(String id, bool active) async {
    if (!await isAdmin()) throw StateError('Admin access is required.');
    await _medicines.doc(id).update({
      'active': active,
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
    required String paymentMethod,
  }) async {
    await ensureBuyerSession();
    if (quantities.isEmpty) throw StateError('Your cart is empty.');
    if (paymentMethod != 'cash_on_delivery') {
      throw StateError('Unsupported payment method.');
    }
    if (name.trim().isEmpty || phone.trim().length != 11 || address.trim().length < 8) {
      throw StateError('Enter valid contact and delivery details.');
    }

    final buyer = _auth.currentUser!;
    final catalogueById = {for (final medicine in catalogue) medicine.id: medicine};
    final order = _orders.doc();
    final cartRef = _carts.doc(buyer.uid);

    // Re-read every selected medicine inside a Firestore transaction so that
    // the order uses the latest published price and stock at submission time.
    await _db.runTransaction((transaction) async {
      // Read the cart before writes so the order and cart clear are atomic.
      await transaction.get(cartRef);
      final items = <Map<String, dynamic>>[];
      var total = 0.0;

      for (final entry in quantities.entries) {
        final medicine = catalogueById[entry.key];
        if (medicine == null) {
          throw StateError('A cart item is no longer available. Refresh your cart.');
        }

        final medicineRef = _medicines.doc(entry.key);
        final freshSnapshot = await transaction.get(medicineRef);
        if (!freshSnapshot.exists) {
          throw StateError('${medicine.name} is no longer available.');
        }
        final fresh = Medicine.fromMap(freshSnapshot.id, freshSnapshot.data()!);

        if (!fresh.active) {
          throw StateError('${fresh.name} is no longer available.');
        }
        if (entry.value < 1 || entry.value > fresh.stock) {
          throw StateError('Insufficient stock for ${fresh.name}.');
        }
        if (fresh.prescriptionRequired && !prescriptionUploaded) {
          throw StateError('A prescription is required for ${fresh.name}.');
        }

        final lineTotal = fresh.price * entry.value;
        total += lineTotal;
        items.add({
          'medicineId': fresh.id,
          'name': fresh.name,
          'strength': fresh.strength,
          'unitPrice': fresh.price,
          'quantity': entry.value,
          'lineTotal': lineTotal,
        });
      }

      transaction.set(order, {
        'buyerUid': buyer.uid,
        'buyerName': name.trim(),
        'buyerPhone': phone.trim(),
        'deliveryAddress': address.trim(),
        'items': items,
        'total': total,
        'status': 'placed',
        'prescriptionUploaded': prescriptionUploaded,
        'paymentMethod': paymentMethod,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(cartRef, {
        'buyerUid': buyer.uid,
        'items': <String, int>{},
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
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
    const transitions = {
      'placed': ['confirmed', 'cancelled'],
      'confirmed': ['preparing', 'cancelled'],
      'preparing': ['out_for_delivery', 'cancelled'],
      'out_for_delivery': ['delivered'],
      'delivered': <String>[],
      'cancelled': <String>[],
    };

    if (!transitions.values.any((next) => next.contains(status))) {
      throw ArgumentError('Invalid order status.');
    }
    if (!await isAdmin()) throw StateError('Admin access is required.');

    final orderRef = _orders.doc(id);
    await _db.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      if (!orderSnapshot.exists) {
        throw StateError('Order not found.');
      }

      final orderData = orderSnapshot.data()!;
      final currentStatus = orderData['status'] as String? ?? 'placed';
      final allowedNext = transitions[currentStatus] ?? const <String>[];
      if (!allowedNext.contains(status)) {
        throw StateError(
          'Cannot move an order from $currentStatus to $status.',
        );
      }

      final orderUpdate = <String, dynamic>{
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Confirming an order validates inventory, recalculates trusted prices,
      // and deducts stock atomically. Duplicate medicine lines are aggregated.
      if (status == 'confirmed') {
        final items = orderData['items'] as List<dynamic>? ?? [];
        if (items.isEmpty) throw StateError('This order has no items.');

        final quantitiesByMedicine = <String, int>{};
        for (final rawItem in items) {
          final item = Map<String, dynamic>.from(rawItem as Map);
          final medicineId = item['medicineId'] as String?;
          final quantity = (item['quantity'] as num?)?.toInt() ?? 0;
          if (medicineId == null || medicineId.isEmpty || quantity < 1) {
            throw StateError('The order contains an invalid medicine item.');
          }
          quantitiesByMedicine.update(
            medicineId,
            (current) => current + quantity,
            ifAbsent: () => quantity,
          );
        }

        final medicineIds = quantitiesByMedicine.keys.toList();
        final refs = <DocumentReference<Map<String, dynamic>>>[];
        final snapshots = <DocumentSnapshot<Map<String, dynamic>>>[];

        for (final medicineId in medicineIds) {
          final medicineRef = _medicines.doc(medicineId);
          refs.add(medicineRef);
          snapshots.add(await transaction.get(medicineRef));
        }

        final confirmedItems = <Map<String, dynamic>>[];
        var confirmedTotal = 0.0;

        for (var index = 0; index < snapshots.length; index++) {
          final snapshot = snapshots[index];
          if (!snapshot.exists) {
            throw StateError('A medicine in this order no longer exists.');
          }

          final medicine = Medicine.fromMap(snapshot.id, snapshot.data()!);
          final quantity = quantitiesByMedicine[medicine.id]!;
          if (!medicine.active || medicine.stock < quantity) {
            throw StateError(
              'Insufficient available stock for ${medicine.name}.',
            );
          }

          final lineTotal = medicine.price * quantity;
          confirmedTotal += lineTotal;
          confirmedItems.add({
            'medicineId': medicine.id,
            'name': medicine.name,
            'strength': medicine.strength,
            'unitPrice': medicine.price,
            'quantity': quantity,
            'lineTotal': lineTotal,
          });
        }

        for (var index = 0; index < snapshots.length; index++) {
          final medicine = Medicine.fromMap(
            snapshots[index].id,
            snapshots[index].data()!,
          );
          final quantity = quantitiesByMedicine[medicine.id]!;
          transaction.update(refs[index], {
            'stock': medicine.stock - quantity,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }

        orderUpdate['items'] = confirmedItems;
        orderUpdate['total'] = confirmedTotal;
      }

      transaction.update(orderRef, orderUpdate);
    });
  }
}
