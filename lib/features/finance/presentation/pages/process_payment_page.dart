import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/finance_bloc.dart';
import '../bloc/finance_event.dart';
import '../bloc/finance_state.dart';

class ProcessPaymentPage extends StatefulWidget {
  final int paymentId;

  const ProcessPaymentPage({
    super.key,
    required this.paymentId,
  });

  @override
  State<ProcessPaymentPage> createState() => _ProcessPaymentPageState();
}

class _ProcessPaymentPageState extends State<ProcessPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _transactionRefController = TextEditingController();
  final _remarksController = TextEditingController();

  String _paymentMode = 'bank_transfer';

  final List<Map<String, dynamic>> _paymentModes = [
    {'value': 'bank_transfer', 'label': 'Bank Transfer', 'icon': Icons.account_balance},
    {'value': 'cash', 'label': 'Cash', 'icon': Icons.money},
    {'value': 'cheque', 'label': 'Cheque', 'icon': Icons.description},
    {'value': 'upi', 'label': 'UPI', 'icon': Icons.qr_code},
  ];

  @override
  void dispose() {
    _transactionRefController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Process Payment'),
      ),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is SalaryPaymentProcessed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payment processed successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is SalaryPaymentProcessError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SalaryPaymentProcessing;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Payment ID info
                Card(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.receipt,
                          color: Theme.of(context).primaryColor,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Payment ID',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '#${widget.paymentId}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Payment mode selection
                const Text(
                  'Select Payment Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2,
                  children: _paymentModes.map((mode) {
                    final isSelected = _paymentMode == mode['value'];
                    return InkWell(
                      onTap: () {
                        setState(() => _paymentMode = mode['value']);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: isSelected
                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              mode['icon'],
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              mode['label'],
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Transaction details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Transaction Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _transactionRefController,
                          decoration: InputDecoration(
                            labelText: _getTransactionRefLabel(),
                            border: const OutlineInputBorder(),
                            hintText: _getTransactionRefHint(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _remarksController,
                          decoration: const InputDecoration(
                            labelText: 'Remarks (optional)',
                            border: OutlineInputBorder(),
                            hintText: 'Any additional notes',
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Warning card
                Card(
                  color: Colors.amber.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.amber[700]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Once processed, this payment cannot be undone. Please verify all details before proceeding.',
                            style: TextStyle(
                              color: Colors.amber[900],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Submit button
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : _submitForm,
                    icon: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle),
                    label: Text(isLoading ? 'Processing...' : 'Process Payment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getTransactionRefLabel() {
    switch (_paymentMode) {
      case 'bank_transfer':
        return 'Transaction Reference';
      case 'cheque':
        return 'Cheque Number';
      case 'upi':
        return 'UPI Transaction ID';
      default:
        return 'Reference Number';
    }
  }

  String _getTransactionRefHint() {
    switch (_paymentMode) {
      case 'bank_transfer':
        return 'Enter bank transaction reference';
      case 'cheque':
        return 'Enter cheque number';
      case 'upi':
        return 'Enter UPI transaction ID';
      default:
        return 'Enter reference number (if any)';
    }
  }

  void _submitForm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to process this payment?'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Payment Mode: '),
                Text(
                  _paymentModes.firstWhere((m) => m['value'] == _paymentMode)['label'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (_transactionRefController.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Text('${_getTransactionRefLabel()}: '),
                  Expanded(
                    child: Text(
                      _transactionRefController.text,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<FinanceBloc>().add(
                    ProcessSalaryPaymentEvent(
                      paymentId: widget.paymentId,
                      paymentMode: _paymentMode,
                      transactionRef: _transactionRefController.text.isNotEmpty
                          ? _transactionRefController.text
                          : null,
                      remarks: _remarksController.text.isNotEmpty
                          ? _remarksController.text
                          : null,
                    ),
                  );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}
