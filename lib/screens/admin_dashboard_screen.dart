import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/pharmacy_application.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'sign_in_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _service = FirestoreService();
  String _filter = 'pending';
  String? _updatingId;

  Future<void> _changeStatus(PharmacyApplication application, String status) async {
    final action = status == 'approved' ? 'approve' : 'reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${status == 'approved' ? 'Approve' : 'Reject'} application?'),
        content: Text('Are you sure you want to $action ${application.pharmacyName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(status == 'approved' ? 'Approve' : 'Reject')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _updatingId = application.id);
    try {
      await _service.updateApplicationStatus(application.id, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Application ${status == 'approved' ? 'approved' : 'rejected'}.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not update application: $error')));
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (route) => false,
    );
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  Widget _statCard(String label, int count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: appBorder)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 7),
            Text('$count', style: const TextStyle(color: brandNavy, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(color: mutedText, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: mutedText),
          const SizedBox(width: 9),
          Expanded(child: Text(value, style: const TextStyle(color: mutedText, fontSize: 12, height: 1.35))),
        ],
      ),
    );
  }

  Widget _applicationCard(PharmacyApplication application) {
    final statusColor = application.status == 'approved'
        ? Colors.green
        : application.status == 'rejected'
            ? Colors.red
            : Colors.orange;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: appBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(application.pharmacyName, style: const TextStyle(color: brandNavy, fontSize: 16, fontWeight: FontWeight.bold))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(application.status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _detailRow(Icons.person_outline, application.ownerName),
          _detailRow(Icons.phone_outlined, application.phone),
          _detailRow(Icons.location_on_outlined, '${application.area}, ${application.address}'),
          _detailRow(Icons.badge_outlined, 'Drug licence: ${application.drugLicense}'),
          _detailRow(Icons.description_outlined, 'Trade licence: ${application.tradeLicense}'),
          _detailRow(Icons.calendar_today_outlined, 'Submitted: ${_formatDate(application.submittedAt)}'),
          if (application.status == 'pending') ...[
            const SizedBox(height: 14),
            if (_updatingId == application.id)
              const Center(child: Padding(padding: EdgeInsets.all(8), child: SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))))
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _changeStatus(application, 'rejected'),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _changeStatus(application, 'approved'),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Approve'),
                      style: FilledButton.styleFrom(backgroundColor: brandTeal, foregroundColor: Colors.white),
                    ),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Distributor Admin'),
        actions: [IconButton(tooltip: 'Sign out', onPressed: _signOut, icon: const Icon(Icons.logout))],
      ),
      body: StreamBuilder<List<PharmacyApplication>>(
        stream: _service.getApplications(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load applications. Check that the Firestore Admin rules are published.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedText),
                ),
              ),
            );
          }
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final applications = snapshot.data!;
          final pending = applications.where((a) => a.status == 'pending').length;
          final approved = applications.where((a) => a.status == 'approved').length;
          final rejected = applications.where((a) => a.status == 'rejected').length;
          final visible = _filter == 'all' ? applications : applications.where((a) => a.status == _filter).toList();

          return RefreshIndicator(
            onRefresh: () async => Future<void>.delayed(const Duration(milliseconds: 350)),
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                const Text('Pharmacy applications', style: TextStyle(color: brandNavy, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Review registration requests submitted by pharmacy owners.', style: TextStyle(color: mutedText, fontSize: 12)),
                const SizedBox(height: 18),
                Row(children: [
                  _statCard('Pending', pending, Icons.hourglass_top, Colors.orange),
                  const SizedBox(width: 9),
                  _statCard('Approved', approved, Icons.check_circle_outline, Colors.green),
                  const SizedBox(width: 9),
                  _statCard('Rejected', rejected, Icons.cancel_outlined, Colors.red),
                ]),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final option in ['pending', 'approved', 'rejected', 'all'])
                      ChoiceChip(
                        label: Text(option[0].toUpperCase() + option.substring(1)),
                        selected: _filter == option,
                        onSelected: (_) => setState(() => _filter = option),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 50),
                    child: Column(
                      children: [
                        const Icon(Icons.inbox_outlined, size: 48, color: mutedText),
                        const SizedBox(height: 12),
                        Text('No ${_filter == 'all' ? '' : '$_filter '}applications found.', style: const TextStyle(color: mutedText)),
                      ],
                    ),
                  )
                else
                  for (final application in visible) _applicationCard(application),
              ],
            ),
          );
        },
      ),
    );
  }
}
