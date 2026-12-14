import 'package:cloud_firestore/cloud_firestore.dart';

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.genericName,
    required this.category,
    required this.manufacturer,
    required this.strength,
    required this.price,
    required this.stock,
    required this.description,
    required this.prescriptionRequired,
    required this.active,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String genericName;
  final String category;
  final String manufacturer;
  final String strength;
  final double price;
  final int stock;
  final String description;
  final bool prescriptionRequired;
  final bool active;
  final String? imageUrl;

  factory Medicine.fromMap(String id, Map<String, dynamic> data) {
    return Medicine(
      id: id,
      name: data['name'] as String? ?? '',
      genericName: data['genericName'] as String? ?? '',
      category: data['category'] as String? ?? '',
      manufacturer: data['manufacturer'] as String? ?? '',
      strength: data['strength'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      description: data['description'] as String? ?? '',
      prescriptionRequired: data['prescriptionRequired'] as bool? ?? false,
      active: data['active'] as bool? ?? true,
      imageUrl: data['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'genericName': genericName,
        'category': category,
        'manufacturer': manufacturer,
        'strength': strength,
        'price': price,
        'stock': stock,
        'description': description,
        'prescriptionRequired': prescriptionRequired,
        'active': active,
        'imageUrl': imageUrl ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
