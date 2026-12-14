import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/medicine.dart';
import '../services/store_service.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  final _service = StoreService();
  final _cart = <String, int>{};
  final _search = TextEditingController();
  late final StreamSubscription<Map<String, int>> _cartSubscription;
  Future<void> _cartSaveQueue = Future<void>.value();
  int _tab = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _cartSubscription = _service.watchBuyerCart().listen((items) {
      if (!mounted) return;
      setState(() {
        _cart
          ..clear()
          ..addAll(items);
      });
    });
  }

  @override
  void dispose() {
    unawaited(_cartSubscription.cancel());
    _search.dispose();
    super.dispose();
  }

  int get _cartCount => _cart.values.fold(0, (sum, value) => sum + value);

  void _setQuantity(String id, int value) {
    setState(() {
      if (value <= 0) {
        _cart.remove(id);
      } else {
        _cart[id] = value;
      }
    });

    final contents = Map<String, int>.from(_cart);
    _cartSaveQueue = _cartSaveQueue.then((_) => _service.saveBuyerCart(contents));
    _cartSaveQueue = _cartSaveQueue.catchError((Object error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cart sync failed: $error')),
        );
      }
    });
  }

  Future<void> _checkout(List<Medicine> catalogue) async {
    if (_cart.isEmpty) return;
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    XFile? prescriptionImage;
    String? prescriptionError;
    const paymentMethod = 'cash_on_delivery';
    final needsPrescription = _cart.entries.any((entry) =>
        entry.value > 0 &&
        catalogue.any((medicine) =>
            medicine.id == entry.key && medicine.prescriptionRequired));
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Delivery details'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Full name'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name.' : null),
                  TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Mobile number'), validator: (v) => (v == null || v.trim().length != 11) ? 'Enter an 11-digit number.' : null),
                  TextFormField(controller: address, minLines: 2, maxLines: 3, decoration: const InputDecoration(labelText: 'Delivery address'), validator: (v) => (v == null || v.trim().length < 8) ? 'Enter a complete address.' : null),
                  const SizedBox(height: 8),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.payments_outlined),
                    title: Text('Cash on Delivery'),
                    subtitle: Text('Pay when your order arrives.'),
                  ),
                  const Divider(height: 1),
                  if (needsPrescription) ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'A prescription image is required for one or more items.',
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (picked != null) {
                          refresh(() {
                            prescriptionImage = picked;
                            prescriptionError = null;
                          });
                        }
                      } catch (error) {
                        refresh(() {
                          prescriptionError = 'Could not select image: $error';
                        });
                      }
                    },
                    icon: const Icon(Icons.upload_file_outlined),
                    label: Text(
                      prescriptionImage == null
                          ? 'Attach prescription image'
                          : 'Choose a different image',
                    ),
                  ),
                  if (prescriptionImage != null)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.image_outlined, color: brandTeal),
                      title: Text(
                        prescriptionImage!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove attachment',
                        onPressed: () => refresh(() {
                          prescriptionImage = null;
                          prescriptionError = null;
                        }),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  if (prescriptionError != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        prescriptionError!,
                        style: const TextStyle(color: Colors.red, fontSize: 11),
                      ),
                    ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                if (needsPrescription && prescriptionImage == null) {
                  refresh(() {
                    prescriptionError = 'Select a prescription image to continue.';
                  });
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Place order'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await _cartSaveQueue;
        final prescriptionStoragePath = prescriptionImage == null
            ? null
            : await _service.uploadPrescription(prescriptionImage!);
        await _service.placeOrder(
          quantities: Map<String, int>.from(_cart),
          catalogue: catalogue,
          name: name.text,
          phone: phone.text,
          address: address.text,
          prescriptionStoragePath: prescriptionStoragePath,
          paymentMethod: paymentMethod,
        );
        if (!mounted) return;
        setState(_cart.clear);
        setState(() => _tab = 2);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placed successfully.')));
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))));
        }
      }
    }
    name.dispose();
    phone.dispose();
    address.dispose();
  }

  Widget _medicineCard(Medicine medicine) {
    final quantity = _cart[medicine.id] ?? 0;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: appBorder)),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 58,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: medicine.imageUrl != null && medicine.imageUrl!.isNotEmpty
                  ? Image.network(
                      medicine.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.medication_outlined,
                        color: brandTeal,
                        size: 28,
                      ),
                    )
                  : const Icon(
                      Icons.medication_outlined,
                      color: brandTeal,
                      size: 28,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(medicine.name, style: const TextStyle(color: brandNavy, fontWeight: FontWeight.bold)),
                if (medicine.genericName.isNotEmpty)
                  Text('Generic: ${medicine.genericName}', style: const TextStyle(color: mutedText, fontSize: 11)),
                if (medicine.strength.isNotEmpty)
                  Text(medicine.strength, style: const TextStyle(color: mutedText, fontSize: 11)),
                Text('${medicine.category} · ${medicine.manufacturer}', style: const TextStyle(color: mutedText, fontSize: 11)),
                if (medicine.description.isNotEmpty)
                  Text(
                    medicine.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: mutedText, fontSize: 10),
                  ),
                const SizedBox(height: 5),
                Text('৳${medicine.price.toStringAsFixed(2)}', style: const TextStyle(color: brandTeal, fontWeight: FontWeight.bold)),
                Text('Stock: ${medicine.stock}', style: const TextStyle(color: mutedText, fontSize: 10)),
                if (medicine.prescriptionRequired) const Text('Prescription required', style: TextStyle(color: Colors.deepOrange, fontSize: 10)),
              ]),
            ),
            if (quantity == 0)
              IconButton.filledTonal(
                onPressed: medicine.stock > 0 ? () => _setQuantity(medicine.id, 1) : null,
                icon: const Icon(Icons.add),
              )
            else
              Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(onPressed: () => _setQuantity(medicine.id, quantity - 1), icon: const Icon(Icons.remove_circle_outline)),
                Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(onPressed: quantity < medicine.stock ? () => _setQuantity(medicine.id, quantity + 1) : null, icon: const Icon(Icons.add_circle_outline)),
              ]),
          ],
        ),
      ),
    );
  }

  Widget _catalogue(List<Medicine> medicines) {
    final filtered = medicines.where((medicine) {
      final q = _query.toLowerCase();
      return medicine.name.toLowerCase().contains(q) ||
          medicine.genericName.toLowerCase().contains(q) ||
          medicine.category.toLowerCase().contains(q);
    }).toList();

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
        child: TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search medicine or generic name'),
        ),
      ),
      Expanded(
        child: filtered.isEmpty
            ? const Center(child: Text('No medicines available yet.'))
            : ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [for (final medicine in filtered) _medicineCard(medicine)]),
      ),
    ]);
  }

  Widget _cartPage(List<Medicine> medicines) {
    final selected = medicines.where((medicine) => (_cart[medicine.id] ?? 0) > 0).toList();
    final total = selected.fold<double>(0, (sum, medicine) => sum + medicine.price * (_cart[medicine.id] ?? 0));
    if (selected.isEmpty) return const Center(child: Text('Your cart is empty. Browse medicines to add items.'));

    return Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [for (final medicine in selected) _medicineCard(medicine)])),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Cart total', style: TextStyle(color: mutedText)),
            Text('৳${total.toStringAsFixed(2)}', style: const TextStyle(color: brandNavy, fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 50, child: FilledButton(onPressed: () => _checkout(medicines), child: const Text('Proceed to checkout'))),
        ]),
      ),
    ]);
  }

  Widget _ordersPage() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.watchBuyerOrders(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Could not load orders: ${snapshot.error}'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final orders = snapshot.data!;
        if (orders.isEmpty) return const Center(child: Text('You have not placed any orders yet.'));
        return ListView(padding: const EdgeInsets.all(16), children: [
          const Text('My orders', style: TextStyle(color: brandNavy, fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final order in orders)
            Card(color: Colors.white, elevation: 0, child: ListTile(
              title: Text('Order ${order['id'].toString().substring(0, 8)}'),
              subtitle: Text('${(order['status'] as String).replaceAll('_', ' ').toUpperCase()} · ${(order['items'] as List).length} item(s)'),
              trailing: Text('৳${(order['total'] as num).toStringAsFixed(0)}', style: const TextStyle(color: brandTeal, fontWeight: FontWeight.bold)),
            )),
        ]);
      },
    );
  }

  Widget _accountPage() {
    return ListView(padding: const EdgeInsets.all(22), children: [
      const Text('Buyer account', style: TextStyle(color: brandNavy, fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      const ListTile(leading: CircleAvatar(child: Icon(Icons.person_outline)), title: Text('PharmaBridge Buyer'), subtitle: Text('Buyer account')),
      OutlinedButton.icon(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SignInScreen()), (route) => false);
        },
        icon: const Icon(Icons.logout),
        label: const Text('Sign out'),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Medicine>>(
      stream: _service.watchCatalogue(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Padding(padding: const EdgeInsets.all(22), child: Text('Catalogue error: ${snapshot.error}'))));
        }
        final medicines = snapshot.data ?? const <Medicine>[];
        final pages = [
          _catalogue(medicines),
          _cartPage(medicines),
          _ordersPage(),
          _accountPage(),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('PharmaBridge BD'), actions: [
            IconButton(onPressed: () => setState(() => _tab = 1), icon: Badge(isLabelVisible: _cartCount > 0, label: Text('$_cartCount'), child: const Icon(Icons.shopping_cart_outlined))),
          ]),
          body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Shop'),
              NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
            ],
          ),
        );
      },
    );
  }
}
