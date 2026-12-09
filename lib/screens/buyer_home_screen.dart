import 'package:flutter/material.dart';

import '../models/pharmacy_application.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

class DemoProduct {
  const DemoProduct({
    required this.name,
    required this.description,
    required this.price,
    required this.mrp,
  });

  final String name;
  final String description;
  final int price;
  final int mrp;
}

const demoProducts = [
  DemoProduct(name: 'Demo Product A', description: 'Sample pack · 10 units', price: 98, mrp: 120),
  DemoProduct(name: 'Demo Product B', description: 'Sample pack · 20 units', price: 301, mrp: 360),
  DemoProduct(name: 'Demo Product C', description: 'Sample pack · 10 units', price: 412, mrp: 500),
  DemoProduct(name: 'Demo Product D', description: 'Sample pack · 15 units', price: 196, mrp: 240),
];

class BuyerHomeScreen extends StatefulWidget {
  const BuyerHomeScreen({super.key, this.application});

  final PharmacyApplication? application;

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  int _tab = 0;
  String _query = '';
  final Map<String, int> _cart = {};

  int get _cartCount => _cart.values.fold(0, (sum, qty) => sum + qty);

  int get _cartTotal => demoProducts.fold(
        0,
        (sum, product) => sum + product.price * (_cart[product.name] ?? 0),
      );

  void _changeQuantity(DemoProduct product, int change) {
    setState(() {
      final next = (_cart[product.name] ?? 0) + change;
      if (next <= 0) {
        _cart.remove(product.name);
      } else {
        _cart[product.name] = next;
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _productTile(DemoProduct product) {
    final quantity = _cart[product.name] ?? 0;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: appBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 56,
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.inventory_2_outlined, color: brandTeal),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(color: brandNavy, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 3),
                  Text(product.description, style: const TextStyle(color: mutedText, fontSize: 11)),
                  const SizedBox(height: 6),
                  Text('Wholesale ৳${product.price}', style: const TextStyle(color: brandTeal, fontWeight: FontWeight.bold, fontSize: 12)),
                  Text('MRP ৳${product.mrp}', style: const TextStyle(color: mutedText, fontSize: 10)),
                ],
              ),
            ),
            if (_tab == 2 && quantity > 0)
              Column(
                children: [
                  IconButton(onPressed: () => _changeQuantity(product, 1), icon: const Icon(Icons.add_circle_outline), visualDensity: VisualDensity.compact),
                  Text('$quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => _changeQuantity(product, -1), icon: const Icon(Icons.remove_circle_outline), visualDensity: VisualDensity.compact),
                ],
              )
            else
              IconButton.filledTonal(
                onPressed: () {
                  _changeQuantity(product, 1);
                  _showMessage('Added to demo cart.');
                },
                icon: const Icon(Icons.add),
              ),
          ],
        ),
      ),
    );
  }

  Widget _homePage() {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 26),
          decoration: const BoxDecoration(
            color: brandNavy,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Good evening', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              Text(
                widget.application?.pharmacyName ?? 'Demo Shapla Pharmacy',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.application == null
                    ? 'Retail · Tier B · Demo account'
                    : 'Registered pharmacy · Approved',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 20),
              InkWell(
                onTap: () => setState(() => _tab = 1),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: mutedText),
                      SizedBox(width: 10),
                      Text('Search brand or generic', style: TextStyle(color: mutedText)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: Chip(label: Text('DEMO DATA'))),
              Row(
                children: [
                  const Expanded(child: _Metric(title: 'Due balance', value: '৳2,150', icon: Icons.account_balance_wallet_outlined)),
                  const SizedBox(width: 12),
                  Expanded(child: _Metric(title: 'Cart items', value: '$_cartCount items', icon: Icons.shopping_cart_outlined)),
                ],
              ),
              const SizedBox(height: 22),
              const Text('Active order', style: TextStyle(color: brandNavy, fontSize: 16, fontWeight: FontWeight.bold)),
              Card(
                color: Colors.white,
                elevation: 0,
                child: const ListTile(
                  title: Text('PB-DEMO-1042', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Your demo order is out for delivery.'),
                  trailing: Icon(Icons.local_shipping_outlined, color: brandTeal),
                ),
              ),
              const SizedBox(height: 18),
              const Text('Browse categories', style: TextStyle(color: brandNavy, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text('Analgesics')),
                  Chip(label: Text('Antibiotics')),
                  Chip(label: Text('Antacids')),
                  Chip(label: Text('Vitamins')),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Popular products', style: TextStyle(color: brandNavy, fontSize: 16, fontWeight: FontWeight.bold)),
                  TextButton(onPressed: () => setState(() => _tab = 1), child: const Text('See all')),
                ],
              ),
              for (final product in demoProducts.take(2)) _productTile(product),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cataloguePage() {
    final products = demoProducts.where((product) {
      final query = _query.toLowerCase();
      return product.name.toLowerCase().contains(query) || product.description.toLowerCase().contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
          child: Text('Catalogue', style: TextStyle(color: brandNavy, fontSize: 24, fontWeight: FontWeight.bold)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text('Sample wholesale catalogue', style: TextStyle(color: mutedText, fontSize: 12)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(hintText: 'Search products', prefixIcon: Icon(Icons.search)),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No matching demo products.'))
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [for (final product in products) _productTile(product)],
                ),
        ),
      ],
    );
  }

  Widget _cartPage() {
    final products = demoProducts.where((p) => (_cart[p.name] ?? 0) > 0).toList();

    if (products.isEmpty) {
      return const Center(child: Text('Your cart is empty. Add demo products from Catalogue.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(20),
          child: Text('My cart', style: TextStyle(color: brandNavy, fontSize: 24, fontWeight: FontWeight.bold)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [for (final product in products) _productTile(product)],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Estimated total', style: TextStyle(color: mutedText)),
                  Text('৳$_cartTotal', style: const TextStyle(color: brandNavy, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => _showMessage('Demo only. No real order was placed.'),
                  child: const Text('Continue to checkout'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ordersPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text('Orders', style: TextStyle(color: brandNavy, fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        _OrderRow('PB-DEMO-1042', '15 Nov 2026', 'Out for delivery', '৳1,216'),
        _OrderRow('PB-DEMO-1031', '09 Nov 2026', 'Delivered', '৳1,934'),
        _OrderRow('PB-DEMO-1017', '28 Oct 2026', 'Delivered', '৳804'),
        SizedBox(height: 8),
        Text('Synthetic training records only.', style: TextStyle(color: mutedText, fontSize: 11)),
      ],
    );
  }

  Widget _accountPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Account', style: TextStyle(color: brandNavy, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18),
        ListTile(
          tileColor: Colors.white,
          leading: const CircleAvatar(
            backgroundColor: brandMint,
            child: Icon(Icons.storefront, color: brandTeal),
          ),
          title: Text(
            widget.application?.pharmacyName ?? 'Demo Shapla Pharmacy',
          ),
          subtitle: Text(
            widget.application == null
                ? 'Training User · Demo account'
                : widget.application!.ownerName + ' · Approved pharmacy',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.location_on_outlined),
          title: const Text('Shop address'),
          subtitle: Text(
            widget.application == null
                ? 'Mirpur, Dhaka · Demo address'
                : widget.application!.area + ' · ' + widget.application!.address,
          ),
        ),
        if (widget.application != null)
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Registered mobile'),
            subtitle: Text(widget.application!.phone),
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const SignInScreen()),
            (route) => false,
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
        const SizedBox(height: 20),
        const Center(child: Text('PharmaBridge BD · Academic Prototype', style: TextStyle(color: mutedText, fontSize: 11))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [_homePage(), _cataloguePage(), _cartPage(), _ordersPage(), _accountPage()];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.grid_view_outlined), label: 'Catalogue'),
          NavigationDestination(icon: Badge(isLabelVisible: _cartCount > 0, label: Text('$_cartCount'), child: const Icon(Icons.shopping_cart_outlined)), label: 'Cart'),
          const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Account'),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.title, required this.value, required this.icon});
  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: brandTeal),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: mutedText, fontSize: 11)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(color: brandNavy, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow(this.id, this.date, this.status, this.amount);
  final String id;
  final String date;
  final String status;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(id, style: const TextStyle(color: brandNavy, fontWeight: FontWeight.bold)),
        subtitle: Text('$date · $status', style: const TextStyle(color: mutedText, fontSize: 11)),
        trailing: Text(amount, style: const TextStyle(color: brandTeal, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
