import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/medicine.dart';
import '../services/store_service.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _service = StoreService();
  int _tab = 0;

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (route) => false,
    );
  }

  Future<void> _editMedicine([Medicine? medicine]) async {
    final name = TextEditingController(text: medicine?.name ?? '');
    final generic = TextEditingController(text: medicine?.genericName ?? '');
    final category = TextEditingController(text: medicine?.category ?? '');
    final manufacturer = TextEditingController(text: medicine?.manufacturer ?? '');
    final strength = TextEditingController(text: medicine?.strength ?? '');
    final price = TextEditingController(text: medicine?.price.toString() ?? '');
    final stock = TextEditingController(text: medicine?.stock.toString() ?? '');
    final description = TextEditingController(text: medicine?.description ?? '');
    var prescription = medicine?.prescriptionRequired ?? false;
    XFile? selectedImage;
    final formKey = GlobalKey<FormState>();

    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(medicine == null ? 'Add medicine' : 'Edit medicine'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _field(name, 'Medicine name'),
                    _field(generic, 'Generic name'),
                    _field(category, 'Category'),
                    _field(manufacturer, 'Manufacturer'),
                    _field(strength, 'Strength / form'),
                    _field(price, 'Price (BDT)', number: true),
                    _field(stock, 'Available stock', number: true),
                    _field(description, 'Description', maxLines: 2),
                    const SizedBox(height: 4),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Product photo',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (selectedImage != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Selected: ${selectedImage!.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: mutedText, fontSize: 11),
                        ),
                      )
                    else if (medicine?.imageUrl?.isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Image.network(
                          medicine!.imageUrl!,
                          height: 90,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Text('Current image unavailable.'),
                        ),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            final picked = await ImagePicker().pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 85,
                            );
                            if (picked != null) {
                              refresh(() => selectedImage = picked);
                            }
                          } catch (error) {
                            _notice('Could not select image: $error');
                          }
                        },
                        icon: const Icon(Icons.image_outlined),
                        label: Text(
                          selectedImage == null
                              ? 'Choose image'
                              : 'Choose another image',
                        ),
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: prescription,
                      onChanged: (value) => refresh(() => prescription = value ?? false),
                      title: const Text('Prescription required'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (save == true) {
      try {
        var imageUrl = medicine?.imageUrl ?? '';
        if (selectedImage != null) {
          imageUrl = await _service.uploadMedicineImage(selectedImage!);
        }
        await _service.saveMedicine(
          id: medicine?.id,
          medicine: Medicine(
            id: medicine?.id ?? '',
            name: name.text.trim(),
            genericName: generic.text.trim(),
            category: category.text.trim(),
            manufacturer: manufacturer.text.trim(),
            strength: strength.text.trim(),
            price: double.parse(price.text.trim()),
            stock: int.parse(stock.text.trim()),
            description: description.text.trim(),
            prescriptionRequired: prescription,
            active: medicine?.active ?? true,
            imageUrl: imageUrl,
          ),
        );
        _notice('Medicine saved.');
      } catch (error) {
        _notice('Save failed: $error');
      }
    }

    for (final controller in [
      name, generic, category, manufacturer, strength, price, stock, description,
    ]) {
      controller.dispose();
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return 'Required';
          if (number && num.tryParse(value.trim()) == null) {
            return 'Enter a valid number';
          }
          if (label == 'Available stock' &&
              (int.tryParse(value.trim()) ?? -1) < 0) {
            return 'Stock must be a whole number of zero or more';
          }
          if (label == 'Price (BDT)' &&
              (double.tryParse(value.trim()) ?? 0) <= 0) {
            return 'Price must be positive';
          }
          return null;
        },
      ),
    );
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  Future<void> _viewPrescription(String storagePath) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: SizedBox(
          width: 420,
          height: 520,
          child: FutureBuilder<Uint8List?>(
            future: _service.loadPrescription(storagePath),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Could not load prescription: ${snapshot.error}'),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final bytes = snapshot.data;
              if (bytes == null) {
                return const Center(child: Text('Prescription image not found.'));
              }
              return Stack(
                children: [
                  Positioned.fill(
                    child: InteractiveViewer(
                      child: Image.memory(bytes, fit: BoxFit.contain),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: IconButton.filledTonal(
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _toggleMedicine(Medicine medicine) async {
    try {
      await _service.setMedicineActive(medicine.id, !medicine.active);
      _notice(medicine.active ? 'Medicine hidden from shop.' : 'Medicine published.');
    } catch (error) {
      _notice('Could not update medicine: $error');
    }
  }

  Widget _productsPage() {
    return StreamBuilder<List<Medicine>>(
      stream: _service.watchAllMedicines(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Medicine load failed: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final medicines = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Medicine catalogue',
                    style: TextStyle(
                      color: brandNavy,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _editMedicine(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (medicines.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: Text('No medicines added yet.')),
              ),
            for (final medicine in medicines)
              Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: brandMint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: medicine.imageUrl != null &&
                            medicine.imageUrl!.isNotEmpty
                        ? Image.network(
                            medicine.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.medication_outlined,
                              color: brandTeal,
                            ),
                          )
                        : const Icon(
                            Icons.medication_outlined,
                            color: brandTeal,
                          ),
                  ),
                  title: Text(
                    medicine.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${medicine.genericName} · ${medicine.manufacturer}\n'
                    '৳${medicine.price.toStringAsFixed(2)} · Stock ${medicine.stock} · '
                    '${medicine.active ? "Active" : "Hidden"}',
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') _editMedicine(medicine);
                      if (value == 'toggle') _toggleMedicine(medicine);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Edit details'),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(medicine.active ? 'Hide from shop' : 'Publish'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _ordersPage() {
    List<String> nextStatuses(String current) {
      switch (current) {
        case 'placed':
          return ['confirmed', 'cancelled'];
        case 'confirmed':
          return ['preparing', 'cancelled'];
        case 'preparing':
          return ['out_for_delivery', 'cancelled'];
        case 'out_for_delivery':
          return ['delivered'];
        default:
          return [];
      }
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.watchAllOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Order load failed: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Customer orders',
              style: TextStyle(
                color: brandNavy,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (orders.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Text('No orders yet.'),
                ),
              ),
            for (final order in orders)
              Card(
                color: Colors.white,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${(order['status'] as String? ?? 'placed') == 'placed' ? 'Buyer estimate' : 'Order total'} · '
                        '৳${(order['total'] as num).toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: brandNavy,
                        ),
                      ),
                      Text(
                        'Order ${order['id'].toString().substring(0, 8)}',
                        style: const TextStyle(
                          color: mutedText,
                          fontSize: 11,
                        ),
                      ),
                      Text('${order['buyerName']} · ${order['buyerPhone']}'),
                      Text(order['deliveryAddress'] as String? ?? ''),
                      const SizedBox(height: 3),
                      const Text(
                        'Payment: Cash on Delivery',
                        style: TextStyle(color: mutedText, fontSize: 11),
                      ),
                      if ((order['prescriptionStoragePath'] as String? ?? '').isNotEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => _viewPrescription(
                              order['prescriptionStoragePath'] as String,
                            ),
                            icon: const Icon(Icons.description_outlined),
                            label: const Text('View prescription'),
                          ),
                        ),
                      const SizedBox(height: 6),
                      for (final item in (order['items'] as List<dynamic>? ?? []))
                        Text('• ${item['name']} × ${item['quantity']}'),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final current = order['status'] as String? ?? 'placed';
                          final choices = nextStatuses(current);
                          return Row(
                            children: [
                              const Text('Order status: '),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: current,
                                  decoration: const InputDecoration(isDense: true),
                                  items: [
                                    DropdownMenuItem(
                                      value: current,
                                      enabled: false,
                                      child: Text(current.replaceAll('_', ' ').toUpperCase()),
                                    ),
                                    ...choices.map(
                                      (status) => DropdownMenuItem(
                                        value: status,
                                        child: Text(status.replaceAll('_', ' ').toUpperCase()),
                                      ),
                                    ),
                                  ],
                                  onChanged: choices.isEmpty
                                      ? null
                                      : (status) {
                                          if (status == null) return;
                                          _service
                                              .updateOrderStatus(order['id'] as String, status)
                                              .then((_) => _notice('Order status updated.'))
                                              .catchError((error) => _notice('Update failed: $error'));
                                        },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _overviewPage() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.watchAllOrders(),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        final total = orders.fold<double>(
          0,
          (sum, order) => sum + ((order['total'] as num?)?.toDouble() ?? 0),
        );
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Admin dashboard',
              style: TextStyle(
                color: brandNavy,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage medicines and customer orders.',
              style: TextStyle(color: mutedText),
            ),
            const SizedBox(height: 18),
            _stat('Orders', orders.length.toString(), Icons.receipt_long_outlined),
            _stat('Order value', '৳${total.toStringAsFixed(0)}', Icons.payments_outlined),
            _stat('Product catalogue', 'Open catalogue tab', Icons.medication_outlined),
          ],
        );
      },
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: Icon(icon, color: brandTeal),
        title: Text(label),
        trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_overviewPage(), _productsPage(), _ordersPage()];
    return Scaffold(
      appBar: AppBar(
        title: const Text('PharmaBridge Admin'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.medication_outlined), label: 'Medicines'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
        ],
      ),
    );
  }
}
