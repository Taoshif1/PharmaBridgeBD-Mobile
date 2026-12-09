import 'package:cloud_firestore/cloud_firestore.dart';

class PharmacyApplication {
  final String id;
  final String pharmacyName;
  final String ownerName;
  final String phone;
  final String drugLicense;
  final String tradeLicense;
  final String area;
  final String address;
  final String status;
  final DateTime submittedAt;
  final String ownerUid;

  const PharmacyApplication({
    required this.id,
    required this.pharmacyName,
    required this.ownerName,
    required this.phone,
    required this.drugLicense,
    required this.tradeLicense,
    required this.area,
    required this.address,
    required this.status,
    required this.submittedAt,
    required this.ownerUid,
  });

  Map<String, dynamic> toMap() {
    return {
      'pharmacyName': pharmacyName,
      'ownerName': ownerName,
      'phone': phone,
      'drugLicense': drugLicense,
      'tradeLicense': tradeLicense,
      'area': area,
      'address': address,
      'status': status,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'ownerUid': ownerUid,
    };
  }

  factory PharmacyApplication.fromMap(String id, Map<String, dynamic> data) {
    return PharmacyApplication(
      id: id,
      pharmacyName: data['pharmacyName'] ?? '',
      ownerName: data['ownerName'] ?? '',
      phone: data['phone'] ?? '',
      drugLicense: data['drugLicense'] ?? '',
      tradeLicense: data['tradeLicense'] ?? '',
      area: data['area'] ?? '',
      address: data['address'] ?? '',
      status: data['status'] ?? 'pending',
      submittedAt: data['submittedAt'] is Timestamp
          ? (data['submittedAt'] as Timestamp).toDate()
          : DateTime.now(),
      ownerUid: data['ownerUid'] ?? '',
    );
  }
}
