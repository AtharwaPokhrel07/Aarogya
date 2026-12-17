import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aarogya/model/healthcare_models.dart';
import 'package:aarogya/view/body/doctor_search_screen.dart';
import 'package:aarogya/view/shared/aarogya_theme.dart';
import 'package:aarogya/viewmodel/app_state_viewmodel.dart';

class QueueStatusScreen extends StatefulWidget {
  final String? initialAppointmentId;

  const QueueStatusScreen({super.key, this.initialAppointmentId});

  @override
  State<QueueStatusScreen> createState() => _QueueStatusScreenState();
}

class _QueueStatusScreenState extends State<QueueStatusScreen> {
  String? _selectedAppointmentId;

  @override
  void initState() {
    super.initState();
    _selectedAppointmentId = widget.initialAppointmentId;
  }

  @override
  void didUpdateWidget(covariant QueueStatusScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialAppointmentId != oldWidget.initialAppointmentId) {
      _selectedAppointmentId = widget.initialAppointmentId;
    }
  }

  /// The selected queue, falling back to the first one.
  QueueStatusModel? _resolveActiveQueue(List<QueueStatusModel> queues) {
    if (queues.isEmpty) return null;
    return queues.firstWhere(
          (q) => q.appointmentId == _selectedAppointmentId,
      orElse: () => queues.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateViewModel>();
    final queues = state.queues;
    final activeQueue = _resolveActiveQueue(queues);

    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Live Queue Status',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
      ),
      body: activeQueue == null
          ? const _EmptyQueueView()
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (queues.length > 1) ...[
            _QueueSelector(
              queues: queues,
              selectedId: activeQueue.appointmentId,
              onSelected: (id) =>
                  setState(() => _selectedAppointmentId = id),
            ),
            const SizedBox(height: 14),
          ],
          _TokenCard(
            queue: activeQueue,
            onRefresh: () {
              state.advanceDemoQueue(activeQueue.appointmentId);
              // Replace any visible snackbar so repeated taps don't stack.
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Queue status refreshed'),
                  ),
                );
            },
          ),
          const SizedBox(height: 16),
          _ConsultationDetailsCard(queue: activeQueue),
          const SizedBox(height: 16),
          _AlertsCard(
            value: activeQueue.notifyWhenNear,
            onChanged: (val) => state.toggleQueueNotification(
              activeQueue.appointmentId,
              val,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyQueueView extends StatelessWidget {
  const _EmptyQueueView();

  @override
  Widget build(BuildContext context) {
    return Center(
      // Scrolls instead of overflowing in landscape or with large text.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AarogyaColors.lightBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                size: 34,
                color: AarogyaColors.blue,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Active Queue Tokens',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AarogyaColors.dark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Book an appointment to receive a live digital OPD queue token.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AarogyaColors.grey),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FindDoctorPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AarogyaColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Find a Doctor'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueSelector extends StatelessWidget {
  final List<QueueStatusModel> queues;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const _QueueSelector({
    required this.queues,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: queues.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final q = queues[index];
          final selected = q.appointmentId == selectedId;
          return ChoiceChip(
            label: Text('${q.yourTokenLabel} · ${q.doctorName}'),
            selected: selected,
            selectedColor: AarogyaColors.blue,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected ? AarogyaColors.blue : AarogyaColors.border,
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : AarogyaColors.grey,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            onSelected: (_) => onSelected(q.appointmentId),
          );
        },
      ),
    );
  }
}

class _TokenCard extends StatelessWidget {
  final QueueStatusModel queue;
  final VoidCallback onRefresh;

  const _TokenCard({required this.queue, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isTurn = queue.patientsAhead == 0;
    final progress = queue.progress.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: aarogyaCardDecoration(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isTurn ? AarogyaColors.lightTeal : AarogyaColors.lightBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              queue.statusStage,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isTurn ? AarogyaColors.successText : AarogyaColors.blue,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your Queue Number',
            style: TextStyle(fontSize: 14, color: AarogyaColors.grey),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              queue.yourTokenLabel,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.bold,
                color: AarogyaColors.dark,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _StatBox(
                label: 'Now Serving',
                value: queue.currentServingLabel,
                foreground: AarogyaColors.teal,
                background: AarogyaColors.lightTeal,
              ),
              const SizedBox(width: 10),
              _StatBox(
                label: 'Ahead of You',
                value: '${queue.patientsAhead}',
                foreground: AarogyaColors.blue,
                background: AarogyaColors.lightBlue,
              ),
              const SizedBox(width: 10),
              _StatBox(
                label: 'Est. Wait',
                value: queue.estimatedWaitMinutes == 0
                    ? 'Now'
                    : '~${queue.estimatedWaitMinutes}m',
                foreground: AarogyaColors.warningText,
                background: AarogyaColors.warningBg,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Queue Progress',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AarogyaColors.dark,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AarogyaColors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AarogyaColors.background,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AarogyaColors.teal,
              ),
              semanticsLabel: 'Queue progress',
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: isTurn ? null : onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: Text(
                isTurn
                    ? 'Please Proceed to ${queue.roomNumber}'
                    : 'Refresh Live Queue Status',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AarogyaColors.blue,
                side: const BorderSide(color: AarogyaColors.blue),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color foreground;
  final Color background;

  const _StatBox({
    required this.label,
    required this.value,
    required this.foreground,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            // Shrinks long values so the three boxes stay the same height.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: foreground,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                color: AarogyaColors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsultationDetailsCard extends StatelessWidget {
  final QueueStatusModel queue;

  const _ConsultationDetailsCard({required this.queue});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: aarogyaCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OPD Consultation Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AarogyaColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          _DetailRow('Doctor', queue.doctorName),
          _DetailRow('Hospital', queue.hospital),
          _DetailRow('Department', queue.department),
          _DetailRow('Consultation Room', queue.roomNumber),
          _DetailRow('Check-In Time', queue.checkInTimeLabel),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: AarogyaColors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AarogyaColors.dark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _AlertsCard({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: aarogyaCardDecoration(),
      child: Material(
        color: Colors.transparent,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          activeThumbColor: AarogyaColors.teal,
          secondary: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AarogyaColors.lightTeal,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AarogyaColors.teal,
              size: 20,
            ),
          ),
          title: const Text(
            'Queue Turn Alerts',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AarogyaColors.dark,
            ),
          ),
          subtitle: const Text(
            'Notify me when 2 patients remain ahead of my token',
            style: TextStyle(fontSize: 12, color: AarogyaColors.grey),
          ),
        ),
      ),
    );
  }
}