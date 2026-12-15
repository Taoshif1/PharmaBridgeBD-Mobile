import 'package:flutter_test/flutter_test.dart';
import 'package:pharmabridge_mobile/models/medicine.dart';

void main() {
  test('Medicine reads catalogue data with numeric values safely', () {
    final medicine = Medicine.fromMap('med-01', {
      'name': 'Demo Paracetamol',
      'genericName': 'Paracetamol',
      'category': 'Analgesic',
      'manufacturer': 'Demo Pharma',
      'strength': '500 mg',
      'price': 12,
      'stock': 100,
      'description': 'Academic sample item',
      'prescriptionRequired': false,
      'active': true,
      'imageUrl': 'https://example.test/paracetamol.png',
    });

    expect(medicine.id, 'med-01');
    expect(medicine.name, 'Demo Paracetamol');
    expect(medicine.price, 12.0);
    expect(medicine.stock, 100);
    expect(medicine.active, isTrue);
    expect(medicine.imageUrl, 'https://example.test/paracetamol.png');
  });
  test('Medicine safely defaults optional image and prescription fields', () {
    final medicine = Medicine.fromMap('med-02', {
      'name': 'Demo Vitamin C',
      'genericName': 'Ascorbic Acid',
      'category': 'Supplement',
      'manufacturer': 'Demo Pharma',
      'strength': '500 mg',
      'price': 8,
      'stock': 25,
      'description': 'Academic sample item',
    });

    expect(medicine.imageUrl, isNull);
    expect(medicine.prescriptionRequired, isFalse);
    expect(medicine.active, isTrue);
  });

}
