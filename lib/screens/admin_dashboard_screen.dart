import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/pharmacy_application.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _service = FirestoreService();
  String _filter = 'all';

  Future<void> _setStatus(PharmacyApplication app, String status) async {
    try {
      await _service.updateApplicationStatus(app.id, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Application status changed to ' + status + '.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: ' + e.toString())),
      );
    }
  }

  Future<void> _confirm(PharmacyApplication app, String status) async {
    final action = status == 'approved' ? 'Approve' : 'Reject';
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(action + ' application?'),
        content: Text(action + ' the registration for ' + app.pharmacyName + '?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text(action)),
        ],
      ),
    );
    if (yes == true) await _setStatus(app, status);
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Distributor Admin Dashboard'),
        actions: [
          IconButton(tooltip: 'Sign out', onPressed: _logout,
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: StreamBuilder<List<PharmacyApplication>>(
        stream: _service.getApplications(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load applications. Check Firestore security rules.\n\n' +
                      snapshot.error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedText),
                ),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final apps = snapshot.data ?? <PharmacyApplication>[];
          final pending = apps.where((a) => a.status == 'pending').length;
          final approved = apps.where((a) => a.status == 'approved').length;
          final rejected = apps.where((a) => a.status == 'rejected').length;
          final visible = _filter == 'all'
              ? apps
              : apps.where((a) => a.status == _filter).toList();

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text('Pharmacy applications',
                  style: TextStyle(color: brandNavy, fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('Review pharmacy registration requests.',
                  style: TextStyle(color: mutedText, fontSize: 13)),
              const SizedBox(height: 18),
              Row(children: [
                _Metric(label: 'Total', count: apps.length),
                const SizedBox(width: 8),
                _Metric(label: 'Pending', count: pending),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _Metric(label: 'Approved', count: approved),
                const SizedBox(width: 8),
                _Metric(label: 'Rejected', count: rejected),
              ]),
              const SizedBox(height: 20),
              Wrap(spacing: 7, children: [
                _Filter(label: 'All', value: 'all', current: _filter,
                    onTap: (v) => setState(() => _filter = v)),
                _Filter(label: 'Pending', value: 'pending', current: _filter,
                    onTap: (v) => setState(() => _filter = v)),
                _Filter(label: 'Approved', value: 'approved', current: _filter,
                    onTap: (v) => setState(() => _filter = v)),
                _Filter(label: 'Rejected', value: 'rejected', current: _filter,
                    onTap: (v) => setState(() => _filter = v)),
              ]),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 44),
                  child: Center(child: Text('No applications found.',
                      style: TextStyle(color: mutedText))),
                )
              else
                ...visible.map((app) => _ApplicationCard(
                  app: app,
                  approve: () => _confirm(app, 'approved'),
                  reject: () => _confirm(app, 'rejected'),
                )),
            ],
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.count});
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white,
        border: Border.all(color: appBorder),
        borderRadius: BorderRadius.circular(13)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(count.toString(), style: const TextStyle(color: brandNavy,
            fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: mutedText, fontSize: 11)),
      ]),
    ),
  );
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.value,
      required this.current, required this.onTap});
  final String label;
  final String value;
  final String current;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: current == value,
    onSelected: (_) => onTap(value),
    selectedColor: brandMint,
    side: BorderSide(color: current == value ? brandTeal : appBorder),
    labelStyle: TextStyle(color: current == value ? brandTeal : mutedText),
  );
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.app, required this.approve,
      required this.reject});
  final PharmacyApplication app;
  final VoidCallback approve;
  final VoidCallback reject;
  @override
  Widget build(BuildContext context) {
    final color = app.status == 'approved'
        ? Colors.green.shade700
        : app.status == 'rejected'
            ? Colors.red.shade700
            : Colors.orange.shade800;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: appBorder)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(app.pharmacyName,
                style: const TextStyle(color: brandNavy, fontSize: 16,
                    fontWeight: FontWeight.bold))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20)),
              child: Text(app.status.toUpperCase(),
                  style: TextStyle(color: color, fontSize: 9,
                      fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 10),
          _Info(icon: Icons.person_outline, value: app.ownerName),
          _Info(icon: Icons.phone_outlined, value: app.phone),
          _Info(icon: Icons.location_on_outlined,
              value: app.area + ' · ' + app.address),
          _Info(icon: Icons.badge_outlined,
              value: 'Drug licence: ' + app.drugLicense),
          _Info(icon: Icons.description_outlined,
              value: 'Trade licence: ' + app.tradeLicense),
          if (app.status == 'pending') ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: reject,
                icon: const Icon(Icons.close, size: 17),
                label: const Text('Reject'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700))),
              const SizedBox(width: 10),
              Expanded(child: FilledButton.icon(
                onPressed: approve,
                icon: const Icon(Icons.check, size: 17),
                label: const Text('Approve'),
                style: FilledButton.styleFrom(backgroundColor: brandTeal))),
            ]),
          ],
        ]),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.value});
  final IconData icon;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 16, color: mutedText),
      const SizedBox(width: 8),
      Expanded(child: Text(value,
          style: const TextStyle(color: mutedText, fontSize: 12))),
    ]),
  );
}
