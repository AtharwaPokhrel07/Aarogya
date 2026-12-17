import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:aarogya/model/healthcare_models.dart';
import 'package:aarogya/view/shared/aarogya_theme.dart';
import 'package:aarogya/viewmodel/app_state_viewmodel.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Paid',
    'Pay at Clinic',
    'Refunded',
  ];

  List<PaymentTransactionModel> _getFilteredTransactions(
      List<PaymentTransactionModel> transactions,
      ) {
    if (_selectedFilter == 'All') return transactions;

    return transactions
        .where((transaction) => transaction.status.label == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AppStateViewModel>().transactions;
    final filtered = _getFilteredTransactions(all);

    // Only completed digital payments contribute to this total.
    final totalPaid = all
        .where((transaction) => transaction.status == PaymentStatus.paid)
        .fold<int>(0, (sum, transaction) => sum + transaction.totalAmount);

    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Payments & Receipts',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: aarogyaCardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AarogyaColors.lightTeal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: AarogyaColors.teal,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Digital Payments',
                          style: TextStyle(
                            fontSize: 13,
                            color: AarogyaColors.grey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NPR $totalPaid',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AarogyaColors.dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${all.length} records',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AarogyaColors.blue,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final selected = _selectedFilter == filter;

                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  selectedColor: AarogyaColors.blue,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected
                        ? AarogyaColors.blue
                        : AarogyaColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AarogyaColors.grey,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (isSelected) {
                    if (isSelected) {
                      setState(() => _selectedFilter = filter);
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 42,
                      color: AarogyaColors.grey,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _selectedFilter == 'All'
                          ? 'No payment transactions yet.'
                          : 'No $_selectedFilter transactions found.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AarogyaColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final transaction = filtered[index];

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentReceiptScreen(
                          transaction: transaction,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: aarogyaCardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                transaction.doctorName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AarogyaColors.dark,
                                ),
                              ),
                            ),
                            _PaymentStatusPill(
                              status: transaction.status,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${transaction.hospital} · ${transaction.method.label}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AarogyaColors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          color: AarogyaColors.border,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              formatReadableDate(transaction.date),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AarogyaColors.grey,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'NPR ${transaction.formattedTotal}',
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                                color: AarogyaColors.dark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right,
                              color: AarogyaColors.blue,
                              size: 18,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentReceiptScreen extends StatelessWidget {
  final PaymentTransactionModel transaction;

  const PaymentReceiptScreen({super.key, required this.transaction});

  String _buildReceiptText() {
    final details = <String>[
      'Aarogya Consultation Receipt',
      'Reference No.: ${transaction.referenceCode}',
      'Date: ${formatReadableDate(transaction.date)}',
      'Patient: ${transaction.patientName}',
      'Doctor: ${transaction.doctorName}',
      'Hospital: ${transaction.hospital}',
      'Payment Method: ${transaction.method.label}',
      'Status: ${transaction.status.label}',
      'Consultation Fee: NPR ${transaction.consultationFee}',
      'Platform / Booking Fee: NPR ${transaction.bookingFee}',
    ];

    if (transaction.discount > 0) {
      details.add('Discount: - NPR ${transaction.discount}');
    }

    details.add('Total Amount: NPR ${transaction.formattedTotal}');
    return details.join('\n');
  }

  Future<void> _copyReceipt(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _buildReceiptText()));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Receipt details copied to clipboard.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AarogyaColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Payment Receipt',
          style: TextStyle(
            color: AarogyaColors.dark,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: AarogyaColors.dark),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: aarogyaCardDecoration(),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.receipt_long_outlined,
                    size: 42,
                    color: AarogyaColors.teal,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Aarogya Consultation Receipt',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AarogyaColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                _PaymentStatusPill(status: transaction.status),
                const SizedBox(height: 16),
                Text(
                  'NPR ${transaction.formattedTotal}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AarogyaColors.blue,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(color: AarogyaColors.border),
                const SizedBox(height: 12),
                _row('Reference No.', transaction.referenceCode),
                _row('Date', formatReadableDate(transaction.date)),
                _row('Patient', transaction.patientName),
                _row('Doctor', transaction.doctorName),
                _row('Hospital', transaction.hospital),
                _row('Payment Method', transaction.method.label),
                const Divider(height: 22, color: AarogyaColors.border),
                _row(
                  'Consultation Fee',
                  'NPR ${transaction.consultationFee}',
                ),
                _row(
                  'Platform / Booking Fee',
                  'NPR ${transaction.bookingFee}',
                ),
                if (transaction.discount > 0)
                  _row('Discount', '- NPR ${transaction.discount}'),
                _row(
                  'Total Amount',
                  'NPR ${transaction.formattedTotal}',
                  bold: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _copyReceipt(context),
              icon: const Icon(Icons.copy_outlined, size: 20),
              label: const Text('Copy Receipt Details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AarogyaColors.teal,
                side: const BorderSide(color: AarogyaColors.teal),
                backgroundColor: Colors.white,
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

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                color: AarogyaColors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: bold ? 15 : 14,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
                color: AarogyaColors.dark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentStatusPill extends StatelessWidget {
  final PaymentStatus status;

  const _PaymentStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color backgroundColor, Color foregroundColor) = switch (status) {
      PaymentStatus.paid => (
      AarogyaColors.lightTeal,
      AarogyaColors.successText,
      ),
      PaymentStatus.payAtClinic => (
      AarogyaColors.lightBlue,
      AarogyaColors.blue,
      ),
      PaymentStatus.pending => (
      AarogyaColors.warningBg,
      AarogyaColors.warningText,
      ),
      PaymentStatus.refunded => (
      AarogyaColors.dangerBg,
      AarogyaColors.dangerText,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foregroundColor,
        ),
      ),
    );
  }
}