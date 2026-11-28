import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DemoDeliveryJob {
  const DemoDeliveryJob({
    required this.id,
    required this.orderId,
    required this.pharmacy,
    required this.area,
    required this.boxes,
    required this.itemCount,
    required this.cashToCollect,
    required this.status,
    this.receiver,
  });

  final String id;
  final String orderId;
  final String pharmacy;
  final String area;
  final int boxes;
  final int itemCount;
  final int cashToCollect;
  final String status;
  final String? receiver;

  DemoDeliveryJob copyWith({String? status, String? receiver}) {
    return DemoDeliveryJob(
      id: id,
      orderId: orderId,
      pharmacy: pharmacy,
      area: area,
      boxes: boxes,
      itemCount: itemCount,
      cashToCollect: cashToCollect,
      status: status ?? this.status,
      receiver: receiver ?? this.receiver,
    );
  }
}

const List<String> deliveryStatuses = [
  'Assigned',
  'Picked up',
  'In transit',
  'Arrived',
  'Handed over',
];

const List<DemoDeliveryJob> initialDemoJobs = [
  DemoDeliveryJob(
    id: 'J-201',
    orderId: 'PB-DEMO-1042',
    pharmacy: 'Demo Shapla Pharmacy',
    area: 'Mirpur 10, Dhaka',
    boxes: 2,
    itemCount: 6,
    cashToCollect: 1216,
    status: 'In transit',
  ),
  DemoDeliveryJob(
    id: 'J-202',
    orderId: 'PB-DEMO-1045',
    pharmacy: 'Sample Nodi Medicine Corner',
    area: 'Pallabi, Dhaka',
    boxes: 3,
    itemCount: 12,
    cashToCollect: 0,
    status: 'Assigned',
  ),
];

class DeliveryJobsScreen extends StatefulWidget {
  const DeliveryJobsScreen({super.key});

  @override
  State<DeliveryJobsScreen> createState() => _DeliveryJobsScreenState();
}

class _DeliveryJobsScreenState extends State<DeliveryJobsScreen> {
  List<DemoDeliveryJob> _jobs = initialDemoJobs;

  Future<void> _openJob(DemoDeliveryJob job) async {
    final updatedJob = await Navigator.of(context).push<DemoDeliveryJob>(
      MaterialPageRoute(
        builder: (context) => DeliveryJobDetailScreen(job: job),
      ),
    );

    if (!mounted || updatedJob == null) return;

    setState(() {
      _jobs = _jobs
          .map((item) => item.id == updatedJob.id ? updatedJob : item)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeJobs = _jobs
        .where((job) =>
            job.status != 'Handed over' && job.status != 'Failed')
        .toList();
    final completedCount =
        _jobs.where((job) => job.status == 'Handed over').length;
    final totalBoxes = activeJobs.fold<int>(
      0,
      (total, job) => total + job.boxes,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: const BoxDecoration(
                color: brandNavy,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DELIVERY PARTNER',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Demo Rider (Training)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _DeliveryMetric(
                        label: 'Active jobs',
                        value: activeJobs.length.toString(),
                      ),
                      const SizedBox(width: 9),
                      _DeliveryMetric(
                        label: 'Completed',
                        value: completedCount.toString(),
                      ),
                      const SizedBox(width: 9),
                      _DeliveryMetric(
                        label: 'Active boxes',
                        value: totalBoxes.toString(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Assigned jobs',
                        style: TextStyle(
                          color: brandNavy,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1D6),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'DEMO DATA',
                          style: TextStyle(
                            color: brandNavy,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (activeJobs.isEmpty)
                    const _EmptyJobs()
                  else
                    for (final job in activeJobs)
                      _JobCard(
                        job: job,
                        onTap: () => _openJob(job),
                      ),
                  if (completedCount > 0) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Completed jobs',
                      style: TextStyle(
                        color: brandNavy,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final job
                        in _jobs.where((item) => item.status == 'Handed over'))
                      _JobCard(job: job, onTap: () => _openJob(job)),
                  ],
                  const SizedBox(height: 14),
                  const Text(
                    'Training workflow only. No live dispatch, GPS tracking or payment collection is connected.',
                    style: TextStyle(
                      color: mutedText,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeliveryJobDetailScreen extends StatefulWidget {
  const DeliveryJobDetailScreen({super.key, required this.job});

  final DemoDeliveryJob job;

  @override
  State<DeliveryJobDetailScreen> createState() =>
      _DeliveryJobDetailScreenState();
}

class _DeliveryJobDetailScreenState extends State<DeliveryJobDetailScreen> {
  late DemoDeliveryJob _job;

  @override
  void initState() {
    super.initState();
    _job = widget.job;
  }

  void _saveStatus(String status) {
    setState(() => _job = _job.copyWith(status: status));
  }

  void _advanceStatus() {
    final currentIndex = deliveryStatuses.indexOf(_job.status);
    if (currentIndex < 0 || currentIndex >= 3) return;

    final nextStatus = deliveryStatuses[currentIndex + 1];
    _saveStatus(nextStatus);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Job status updated to $nextStatus.')),
    );
  }

  Future<void> _openHandoff() async {
    final result = await Navigator.of(context).push<DemoDeliveryJob>(
      MaterialPageRoute(
        builder: (context) => HandoffConfirmationScreen(job: _job),
      ),
    );

    if (!mounted || result == null) return;

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = deliveryStatuses.indexOf(_job.status);
    final canAdvance = currentIndex >= 0 && currentIndex < 3;
    final isArrived = _job.status == 'Arrived';
    final isComplete = _job.status == 'Handed over';

    return Scaffold(
      appBar: AppBar(
        title: Text('Job ${_job.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(_job),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 118,
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map_outlined,
                    color: brandTeal,
                    size: 30,
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Route map placeholder',
                    style: TextStyle(
                      color: brandNavy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Live navigation is not connected',
                    style: TextStyle(color: mutedText, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _InfoCard(
              title: _job.pharmacy,
              subtitle: _job.area,
              trailing: _StatusLabel(_job.status),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DetailTag(icon: Icons.inventory_2_outlined, text: '${_job.boxes} sealed boxes'),
                  _DetailTag(icon: Icons.receipt_long_outlined, text: '${_job.itemCount} line items'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _InfoCard(
              title: 'Order information',
              subtitle: _job.orderId,
              child: Column(
                children: [
                  _DataRow(
                    label: 'Cash to collect (manual)',
                    value: _job.cashToCollect == 0
                        ? 'None'
                        : '৳${_job.cashToCollect}',
                  ),
                  if (_job.receiver != null)
                    _DataRow(label: 'Received by', value: _job.receiver!),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _InfoCard(
              title: 'Delivery progress',
              subtitle: 'Update one permitted step at a time.',
              child: Column(
                children: [
                  for (var i = 0; i < deliveryStatuses.length; i++)
                    _ProgressRow(
                      label: deliveryStatuses[i],
                      complete: i <= currentIndex,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5E4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Riders see sealed box counts only. Product names and customer medical information are not displayed. Do not open packages.',
                style: TextStyle(
                  color: brandNavy,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: isComplete
              ? FilledButton(
                  onPressed: () => Navigator.of(context).pop(_job),
                  child: const Text('Back to jobs'),
                )
              : isArrived
                  ? FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: brandTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _openHandoff,
                      child: const Text('Confirm handoff'),
                    )
                  : FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: brandTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: canAdvance ? _advanceStatus : null,
                      child: Text(
                        canAdvance
                            ? 'Update to ${deliveryStatuses[currentIndex + 1]}'
                            : 'No further status',
                      ),
                    ),
        ),
      ),
    );
  }
}

class HandoffConfirmationScreen extends StatefulWidget {
  const HandoffConfirmationScreen({super.key, required this.job});

  final DemoDeliveryJob job;

  @override
  State<HandoffConfirmationScreen> createState() =>
      _HandoffConfirmationScreenState();
}

class _HandoffConfirmationScreenState
    extends State<HandoffConfirmationScreen> {
  final _receiverController = TextEditingController();
  bool _boxesIntact = false;
  bool _cashConfirmed = false;

  @override
  void initState() {
    super.initState();
    _cashConfirmed = widget.job.cashToCollect == 0;
  }

  @override
  void dispose() {
    _receiverController.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_boxesIntact ||
        !_cashConfirmed ||
        _receiverController.text.trim().isEmpty) {
      return;
    }

    final completedJob = widget.job.copyWith(
      status: 'Handed over',
      receiver: _receiverController.text.trim(),
    );

    Navigator.of(context).pop(completedJob);
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _boxesIntact &&
        _cashConfirmed &&
        _receiverController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Handoff confirmation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.job.pharmacy,
              style: const TextStyle(
                color: brandNavy,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${widget.job.id} · ${widget.job.orderId}',
              style: const TextStyle(color: mutedText, fontSize: 12),
            ),
            const SizedBox(height: 22),
            CheckboxListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              value: _boxesIntact,
              activeColor: brandTeal,
              onChanged: (value) {
                setState(() => _boxesIntact = value ?? false);
              },
              title: Text(
                '${widget.job.boxes} sealed boxes handed over intact',
                style: const TextStyle(color: brandNavy, fontSize: 13),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (widget.job.cashToCollect > 0)
              CheckboxListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                value: _cashConfirmed,
                activeColor: brandTeal,
                onChanged: (value) {
                  setState(() => _cashConfirmed = value ?? false);
                },
                title: Text(
                  'Collected ৳${widget.job.cashToCollect} cash (manual demo record)',
                  style: const TextStyle(color: brandNavy, fontSize: 13),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _receiverController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Received by (name)',
                hintText: 'e.g. Shop staff',
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: brandMint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Photo, signature and cash reconciliation are not connected. This confirmation changes only local demo state.',
                style: TextStyle(
                  color: brandNavy,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: brandTeal,
                foregroundColor: Colors.white,
              ),
              onPressed: canSubmit ? _confirm : null,
              child: const Text('Confirm handoff'),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeliveryMetric extends StatelessWidget {
  const _DeliveryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final DemoDeliveryJob job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: appBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${job.id} · ${job.pharmacy}',
                      style: const TextStyle(
                        color: brandNavy,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: mutedText,
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: mutedText,
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    job.area,
                    style: const TextStyle(color: mutedText, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatusLabel(job.status),
                  Text(
                    '${job.boxes} boxes · ${job.cashToCollect == 0 ? "No collection" : "৳${job.cashToCollect}"}',
                    style: const TextStyle(color: mutedText, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel(this.status);

  final String status;

  @override
  Widget build(BuildContext context) {
    final isDone = status == 'Handed over';
    final isMoving = status == 'In transit' || status == 'Arrived';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: isDone
            ? brandMint
            : isMoving
                ? const Color(0xFFE8F1FA)
                : const Color(0xFFFFF1D6),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: isDone
              ? brandTeal
              : isMoving
                  ? const Color(0xFF285D82)
                  : brandNavy,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: brandNavy,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: mutedText, fontSize: 11),
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _DetailTag extends StatelessWidget {
  const _DetailTag({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: brandTeal),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(color: mutedText, fontSize: 10),
        ),
      ],
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: mutedText, fontSize: 11),
          ),
          Text(
            value,
            style: const TextStyle(
              color: brandNavy,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.complete,
  });

  final String label;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle : Icons.radio_button_unchecked,
            color: complete ? brandTeal : appBorder,
            size: 18,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: complete ? brandNavy : mutedText,
              fontSize: 11,
              fontWeight: complete ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyJobs extends StatelessWidget {
  const _EmptyJobs();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: appBorder),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.task_alt,
            color: brandTeal,
            size: 36,
          ),
          SizedBox(height: 10),
          Text(
            'No active jobs',
            style: TextStyle(
              color: brandNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'New demo assignments will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedText, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
