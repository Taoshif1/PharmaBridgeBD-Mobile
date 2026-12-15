import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/medicine.dart';

class StoreService {
  StoreService({
    FirebaseFirestore? db,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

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

  Future<String> uploadMedicineImage(XFile image) async {
    if (!await isAdmin()) {
      throw StateError('Only Admin can upload medicine images.');
    }
    final user = _auth.currentUser!;
    final storagePath = await _uploadImage(
      image,
      'medicine_images/${user.uid}',
    );
    return _storage.ref(storagePath).getDownloadURL();
  }

  Future<String> uploadPrescription(XFile image) async {
    await ensureBuyerSession();
    final user = _auth.currentUser!;
    return _uploadImage(image, 'prescriptions/${user.uid}');
  }

  Future<String> _uploadImage(XFile image, String folder) async {
    final extension = image.name.split('.').last.toLowerCase();
    const mimeTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };
    final contentType = mimeTypes[extension];
    if (contentType == null) {
      throw StateError('Choose a JPG, PNG or WEBP image.');
    }

    final bytes = await image.readAsBytes();
    const maximumBytes = 5 * 1024 * 1024;
    if (bytes.isEmpty || bytes.length > maximumBytes) {
      throw StateError('Image must be smaller than 5 MB.');
    }

    final fileName = '${DateTime.now().microsecondsSinceEpoch}.$extension';
    final reference = _storage.ref().child('$folder/$fileName');
    await reference.putData(
      bytes,
      SettableMetadata(
        contentType: contentType,
        cacheControl: folder.startsWith('medicine_images/')
            ? 'public,max-age=3600'
            : 'private,no-store',
      ),
    );
    return reference.fullPath;
  }

  Future<void> _verifyPrescriptionForOwner(
    String storagePath,
    String ownerUid,
  ) async {
    final expectedPrefix = 'prescriptions/$ownerUid/';
    if (!storagePath.startsWith(expectedPrefix) ||
        storagePath.split('/').length != 3) {
      throw StateError('The prescription attachment does not belong to this Buyer.');
    }

    final metadata = await _storage.ref(storagePath).getMetadata();
    const allowedTypes = {'image/jpeg', 'image/png', 'image/webp'};
    if (!allowedTypes.contains(metadata.contentType) ||
        metadata.size == null ||
        metadata.size! <= 0 ||
        metadata.size! > 5 * 1024 * 1024) {
      throw StateError('The prescription image is invalid or exceeds 5 MB.');
    }
  }

  Future<Uint8List?> loadPrescription(String storagePath) async {
    if (storagePath.isEmpty) return null;
    final bytes = await _storage.ref(storagePath).getData(5 * 1024 * 1024);
    return bytes;
  }

  Stream<List<Medicine>> watchCatalogue() {
    return _medicines.where('active', isEqualTo: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Medicine.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) =>
                a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        );
  }

  Stream<List<Medicine>> watchAllMedicines() {
    return _medicines.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Medicine.fromMap(doc.id, doc.data()))
              .toList()
            ..sort((a, b) =>
                a.name.toLowerCase().compareTo(b.name.toLowerCase())),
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
    required String? prescriptionStoragePath,
    required String paymentMethod,
  }) async {
    await ensureBuyerSession();
    if (quantities.isEmpty) throw StateError('Your cart is empty.');
    if (quantities.length > 20) {
      throw StateError('An order can contain up to 20 different medicines.');
    }
    if (paymentMethod != 'cash_on_delivery') {
      throw StateError('Unsupported payment method.');
    }
    if (name.trim().isEmpty ||
        name.trim().length > 100 ||
        !RegExp(r'^[0-9]{11}$').hasMatch(phone.trim()) ||
        address.trim().length < 8 ||
        address.trim().length > 500) {
      throw StateError('Enter a valid name, 11-digit mobile number and delivery address.');
    }

    final buyer = _auth.currentUser!;
    if (prescriptionStoragePath != null && prescriptionStoragePath.isNotEmpty) {
      await _verifyPrescriptionForOwner(prescriptionStoragePath, buyer.uid);
    }
    final catalogueById = {
      for (final medicine in catalogue) medicine.id: medicine
    };
    final order = _orders.doc();
    final cartRef = _carts.doc(buyer.uid);

    await _db.runTransaction((transaction) async {
      await transaction.get(cartRef);
      final items = <Map<String, dynamic>>[];
      var total = 0.0;
      var prescriptionRequired = false;

      for (final entry in quantities.entries) {
        final medicine = catalogueById[entry.key];
        if (medicine == null) {
          throw StateError(
            'A cart item is no longer available. Refresh your cart.',
          );
        }

        final medicineRef = _medicines.doc(entry.key);
        final freshSnapshot = await transaction.get(medicineRef);
        if (!freshSnapshot.exists) {
          throw StateError('${medicine.name} is no longer available.');
        }
        final fresh = Medicine.fromMap(
          freshSnapshot.id,
          freshSnapshot.data()!,
        );

        if (!fresh.active) {
          throw StateError('${fresh.name} is no longer available.');
        }
        if (entry.value < 1 || entry.value > fresh.stock) {
          throw StateError('Insufficient stock for ${fresh.name}.');
        }
        if (fresh.prescriptionRequired) {
          prescriptionRequired = true;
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

      if (prescriptionRequired &&
          (prescriptionStoragePath == null ||
              prescriptionStoragePath.isEmpty)) {
        throw StateError(
          'Upload a prescription image for the selected medicine.',
        );
      }

      transaction.set(order, {
        'buyerUid': buyer.uid,
        'buyerName': name.trim(),
        'buyerPhone': phone.trim(),
        'deliveryAddress': address.trim(),
        'items': items,
        'total': total,
        'status': 'placed',
        'prescriptionUploaded': prescriptionStoragePath != null &&
            prescriptionStoragePath.isNotEmpty,
        'prescriptionStoragePath': prescriptionStoragePath ?? '',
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
          (snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList()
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
          (snapshot) => snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList()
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
    if (status == 'confirmed') {
      final preview = await orderRef.get();
      final previewData = preview.data();
      if (previewData != null) {
        final storagePath =
            previewData['prescriptionStoragePath'] as String? ?? '';
        if (storagePath.isNotEmpty) {
          final buyerUid = previewData['buyerUid'] as String? ?? '';
          await _verifyPrescriptionForOwner(storagePath, buyerUid);
        }
      }
    }

    await _db.runTransaction((transaction) async {
      final orderSnapshot = await transaction.get(orderRef);
      if (!orderSnapshot.exists) throw StateError('Order not found.');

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

      final shouldRestoreStock = status == 'cancelled' &&
          (currentStatus == 'confirmed' || currentStatus == 'preparing');

      if (status == 'confirmed' || shouldRestoreStock) {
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
        var orderRequiresPrescription = false;

        for (var index = 0; index < snapshots.length; index++) {
          final snapshot = snapshots[index];
          if (!snapshot.exists) {
            throw StateError('A medicine in this order no longer exists.');
          }

          final medicine = Medicine.fromMap(
            snapshot.id,
            snapshot.data()!,
          );
          final quantity = quantitiesByMedicine[medicine.id]!;

          if (status == 'confirmed' &&
              (!medicine.active || medicine.stock < quantity)) {
            throw StateError(
              'Insufficient available stock for ${medicine.name}.',
            );
          }

          if (status == 'confirmed' && medicine.prescriptionRequired) {
            orderRequiresPrescription = true;
          }

          if (status == 'confirmed') {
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
        }

        if (status == 'confirmed' &&
            orderRequiresPrescription &&
            (orderData['prescriptionStoragePath'] as String? ?? '').isEmpty) {
          throw StateError(
            'This order contains a prescription-required medicine but no prescription was attached.',
          );
        }

        for (var index = 0; index < snapshots.length; index++) {
          final medicine = Medicine.fromMap(
            snapshots[index].id,
            snapshots[index].data()!,
          );
          final quantity = quantitiesByMedicine[medicine.id]!;
          transaction.update(refs[index], {
            'stock': shouldRestoreStock
                ? medicine.stock + quantity
                : medicine.stock - quantity,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }

        if (status == 'confirmed') {
          orderUpdate['items'] = confirmedItems;
          orderUpdate['total'] = confirmedTotal;
        }
      }

      transaction.update(orderRef, orderUpdate);
    });
  }
}
