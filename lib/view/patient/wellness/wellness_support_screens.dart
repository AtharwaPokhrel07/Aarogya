import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aarogya/model/healthcare_models.dart';
import 'package:aarogya/view/shared/aarogya_theme.dart';
import 'package:aarogya/viewmodel/app_state_viewmodel.dart';

// ---------------------------------------------------------------------------
// 1. VACCINATION REMINDERS SCREEN
// ---------------------------------------------------------------------------

class VaccinationRemindersScreen extends StatelessWidget {
  const VaccinationRemindersScreen({super.key});

  void _showAddVaccineDialog(BuildContext context) {
    final nameController = TextEditingController();
    final doseController = TextEditingController(text: 'Booster Dose');
    final dueDateController = TextEditingController(text: 'Dec 20, 2026');
    final clinicController = TextEditingController(
      text: 'HAMS Hospital Immunization Clinic',
    );
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Add Vaccination Reminder',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Vaccine Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: doseController,
                  decoration: const InputDecoration(
                    labelText: 'Dose Info (e.g. Annual Dose)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: dueDateController,
                  decoration: const InputDecoration(
                    labelText: 'Due Date (e.g. Dec 20, 2026)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: clinicController,
                  decoration: const InputDecoration(
                    labelText: 'Clinic / Hospital',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context.read<AppStateViewModel>().addVaccinationReminder(
                VaccinationReminderModel(
                  id: 'vac_${DateTime.now().millisecondsSinceEpoch}',
                  vaccineName: nameController.text.trim(),
                  doseInfo: doseController.text.trim().isEmpty
                      ? 'Standard Dose'
                      : doseController.text.trim(),
                  dueDateLabel: dueDateController.text.trim(),
                  status: 'Upcoming',
                  clinicName: clinicController.text.trim().isEmpty
                      ? 'Preventive Care Clinic'
                      : clinicController.text.trim(),
                  notes: notesController.text.trim(),
                ),
              );
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Vaccination reminder added')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AarogyaColors.teal,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  (Color bg, Color fg) _statusColors(String status) {
    switch (status) {
      case 'Completed':
        return (AarogyaColors.lightTeal, AarogyaColors.successText);
      case 'Due Soon':
        return (AarogyaColors.warningBg, AarogyaColors.warningText);
      default:
        return (AarogyaColors.lightBlue, AarogyaColors.blue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateViewModel>();
    final vaccines = state.vaccinations;
    final upcomingCount =
        vaccines.where((v) => v.status != 'Completed').length;
    final completedCount = vaccines.length - upcomingCount;

    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Vaccination Reminders',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddVaccineDialog(context),
        backgroundColor: AarogyaColors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Vaccine',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: aarogyaCardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AarogyaColors.lightBlue,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.vaccines_outlined,
                    color: AarogyaColors.blue,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Immunization Status',
                        style: TextStyle(
                          fontSize: 13,
                          color: AarogyaColors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$upcomingCount upcoming · $completedCount completed',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AarogyaColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (vaccines.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: aarogyaCardDecoration(),
              child: const Text(
                'No vaccination reminders recorded yet.',
                style: TextStyle(color: AarogyaColors.grey),
              ),
            )
          else
            ...vaccines.map((item) {
              final (bg, fg) = _statusColors(item.status);
              final isCompleted = item.status == 'Completed';
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: aarogyaCardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.vaccineName,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: AarogyaColors.dark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.doseInfo,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AarogyaColors.teal,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: AarogyaColors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Due: ${item.dueDateLabel}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AarogyaColors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_hospital_outlined,
                          size: 14,
                          color: AarogyaColors.grey,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.clinicName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AarogyaColors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        item.notes,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AarogyaColors.dark,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (!isCompleted) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            state.markVaccinationCompleted(item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${item.vaccineName} marked as completed',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline, size: 17),
                          label: const Text('Mark Completed'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AarogyaColors.teal,
                            side: const BorderSide(color: AarogyaColors.teal),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. HEALTH INSURANCE SCREEN
// ---------------------------------------------------------------------------

class HealthInsuranceScreen extends StatelessWidget {
  const HealthInsuranceScreen({super.key});

  String _formatNpr(int amount) {
    final raw = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      final positionFromEnd = raw.length - i;
      buffer.write(raw[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return 'NPR ${buffer.toString()}';
  }

  void _showEditInsuranceDialog(
    BuildContext context,
    HealthInsuranceModel current,
  ) {
    final providerController = TextEditingController(text: current.providerName);
    final policyController = TextEditingController(text: current.policyNumber);
    final memberController = TextEditingController(text: current.memberId);
    final planController = TextEditingController(text: current.planType);
    final validController = TextEditingController(text: current.validUntil);
    final helplineController = TextEditingController(
      text: current.emergencyHelpline,
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Edit Insurance Policy',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: providerController,
                  decoration: const InputDecoration(
                    labelText: 'Provider Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: policyController,
                  decoration: const InputDecoration(
                    labelText: 'Policy Number',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: memberController,
                  decoration: const InputDecoration(
                    labelText: 'Member ID',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: planController,
                  decoration: const InputDecoration(
                    labelText: 'Plan Type',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: validController,
                  decoration: const InputDecoration(
                    labelText: 'Valid Until',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: helplineController,
                  decoration: const InputDecoration(
                    labelText: 'Emergency Helpline',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              context.read<AppStateViewModel>().updateHealthInsurance(
                current.copyWith(
                  providerName: providerController.text.trim(),
                  policyNumber: policyController.text.trim(),
                  memberId: memberController.text.trim(),
                  planType: planController.text.trim(),
                  validUntil: validController.text.trim(),
                  emergencyHelpline: helplineController.text.trim(),
                ),
              );
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Insurance details updated')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AarogyaColors.teal,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final insurance = context.watch<AppStateViewModel>().healthInsurance;
    final usedRatio = insurance.coverageAmountNpr > 0
        ? (insurance.usedAmountNpr / insurance.coverageAmountNpr)
              .clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Health Insurance',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
        actions: [
          IconButton(
            tooltip: 'Edit Policy',
            icon: const Icon(Icons.edit_outlined, color: AarogyaColors.blue),
            onPressed: () => _showEditInsuranceDialog(context, insurance),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AarogyaColors.blue, AarogyaColors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A2196E5),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.health_and_safety_outlined,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        insurance.providerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  insurance.planType,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _cardMeta('Policy Number', insurance.policyNumber),
                    ),
                    Expanded(
                      child: _cardMeta('Member ID', insurance.memberId),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _cardMeta('Valid Until', insurance.validUntil),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: aarogyaCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Annual Coverage Utilization',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AarogyaColors.dark,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: usedRatio,
                    minHeight: 10,
                    backgroundColor: AarogyaColors.lightBlue,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AarogyaColors.teal,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _amountColumn(
                      'Total Coverage',
                      _formatNpr(insurance.coverageAmountNpr),
                      AarogyaColors.dark,
                    ),
                    _amountColumn(
                      'Claimed',
                      _formatNpr(insurance.usedAmountNpr),
                      AarogyaColors.warningText,
                    ),
                    _amountColumn(
                      'Remaining',
                      _formatNpr(insurance.remainingAmountNpr),
                      AarogyaColors.successText,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: aarogyaCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Covered Family Members',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: AarogyaColors.dark,
                  ),
                ),
                const SizedBox(height: 10),
                ...insurance.coveredMembers.map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 18,
                          color: AarogyaColors.teal,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            member,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AarogyaColors.dark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: aarogyaCardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AarogyaColors.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.support_agent_outlined,
                    color: AarogyaColors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '24/7 Insurance Helpline',
                        style: TextStyle(
                          fontSize: 13,
                          color: AarogyaColors.grey,
                        ),
                      ),
                      Text(
                        insurance.emergencyHelpline,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: AarogyaColors.dark,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Dialing helpline ${insurance.emergencyHelpline}...',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AarogyaColors.teal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Call'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardMeta(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _amountColumn(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AarogyaColors.grey),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. EMERGENCY CONTACTS & HELPLINES SCREEN
// ---------------------------------------------------------------------------

class EmergencyContactsScreen extends StatelessWidget {
  const EmergencyContactsScreen({super.key});

  static const List<({String title, String number, IconData icon})>
  _nationalHelplines = [
    (
      title: 'Ambulance (Nepal)',
      number: '102',
      icon: Icons.local_hospital_outlined,
    ),
    (
      title: 'Police Emergency',
      number: '100',
      icon: Icons.local_police_outlined,
    ),
    (
      title: 'Fire Brigade',
      number: '101',
      icon: Icons.local_fire_department_outlined,
    ),
    (
      title: 'MoHP Health Hotline',
      number: '1115',
      icon: Icons.medical_services_outlined,
    ),
  ];

  void _showAddContactDialog(BuildContext context) {
    final nameController = TextEditingController();
    final relationController = TextEditingController();
    final phoneController = TextEditingController();
    bool isPrimary = false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Add Emergency Contact',
            style: TextStyle(
              color: AarogyaColors.dark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: relationController,
                    decoration: const InputDecoration(
                      labelText: 'Relationship (e.g. Mother, Doctor)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Enter a valid phone number'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: AarogyaColors.teal,
                    title: const Text(
                      'Set as Primary Contact',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AarogyaColors.dark,
                      ),
                    ),
                    value: isPrimary,
                    onChanged: (v) =>
                        setDialogState(() => isPrimary = v ?? false),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                context.read<AppStateViewModel>().addEmergencyContact(
                  EmergencyContactModel(
                    id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameController.text.trim(),
                    relation: relationController.text.trim(),
                    phone: phoneController.text.trim(),
                    isPrimary: isPrimary,
                  ),
                );
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Emergency contact added')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AarogyaColors.teal,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppStateViewModel>();
    final contacts = state.emergencyContacts;

    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Emergency Contacts',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddContactDialog(context),
        backgroundColor: AarogyaColors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text(
          'Add Contact',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          const Text(
            'National Emergency Helplines',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AarogyaColors.dark,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.9,
            ),
            itemCount: _nationalHelplines.length,
            itemBuilder: (context, index) {
              final helpline = _nationalHelplines[index];
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Dialing ${helpline.title} (${helpline.number})...',
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: aarogyaCardDecoration(radius: 16),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AarogyaColors.dangerBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          helpline.icon,
                          color: AarogyaColors.dangerText,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              helpline.number,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AarogyaColors.dangerText,
                              ),
                            ),
                            Text(
                              helpline.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AarogyaColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Saved Personal Contacts',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AarogyaColors.dark,
            ),
          ),
          const SizedBox(height: 10),
          if (contacts.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: aarogyaCardDecoration(),
              child: const Text(
                'No emergency contacts saved yet. Tap "Add Contact" to add one.',
                style: TextStyle(color: AarogyaColors.grey),
              ),
            )
          else
            ...contacts.map(
              (contact) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: aarogyaCardDecoration(),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: contact.isPrimary
                            ? AarogyaColors.dangerBg
                            : AarogyaColors.lightBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: contact.isPrimary
                            ? AarogyaColors.dangerText
                            : AarogyaColors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  contact.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AarogyaColors.dark,
                                  ),
                                ),
                              ),
                              if (contact.isPrimary) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AarogyaColors.dangerBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'Primary',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: AarogyaColors.dangerText,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${contact.relation} · ${contact.phone}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AarogyaColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Call',
                      icon: const Icon(
                        Icons.call_outlined,
                        color: AarogyaColors.teal,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Calling ${contact.name} (${contact.phone})...',
                            ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AarogyaColors.dangerText,
                      ),
                      onPressed: () {
                        state.removeEmergencyContact(contact.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Removed ${contact.name}'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
