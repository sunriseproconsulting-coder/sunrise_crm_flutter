import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/finance.dart';
import '../bloc/finance_bloc.dart';
import '../bloc/finance_event.dart';
import '../bloc/finance_state.dart';
import '../widgets/salary_card.dart';

class SalaryPaymentsPage extends StatefulWidget {
  const SalaryPaymentsPage({super.key});

  @override
  State<SalaryPaymentsPage> createState() => _SalaryPaymentsPageState();
}

class _SalaryPaymentsPageState extends State<SalaryPaymentsPage> {
  late int _selectedMonth;
  late int _selectedYear;
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
    _loadPayments();
  }

  void _loadPayments() {
    context.read<FinanceBloc>().add(
          LoadSalaryPayments(
            FinanceFilter(
              month: _selectedMonth,
              year: _selectedYear,
              status: _statusFilter,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salary Payments'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _statusFilter = value == 'all' ? null : value;
              });
              _loadPayments();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'pending', child: Text('Pending')),
              const PopupMenuItem(value: 'paid', child: Text('Paid')),
              const PopupMenuItem(value: 'cancelled', child: Text('Cancelled')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _selectMonth,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _generatePayroll,
        icon: const Icon(Icons.receipt_long),
        label: const Text('Generate Payroll'),
      ),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is PayrollGenerated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payroll generated: ${state.payments.length} payments'),
                backgroundColor: Colors.green,
              ),
            );
            _loadPayments();
          }
          if (state is PayrollGenerateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state is SalaryPaymentProcessed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payment processed successfully'),
                backgroundColor: Colors.green,
              ),
            );
            _loadPayments();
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
          return Column(
            children: [
              // Month selector
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _previousMonth,
                      ),
                      Text(
                        _getMonthYearString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _buildPaymentsList(state),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentsList(FinanceState state) {
    if (state is SalaryPaymentsLoading || state is PayrollGenerating) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is SalaryPaymentsError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(state.message),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPayments,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is SalaryPaymentsLoaded) {
      if (state.payments.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.payments_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No salary payments for ${_getMonthYearString()}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _generatePayroll,
                icon: const Icon(Icons.receipt_long),
                label: const Text('Generate Payroll'),
              ),
            ],
          ),
        );
      }

      // Calculate totals
      double totalNet = 0;
      int pendingCount = 0;
      int paidCount = 0;

      for (final payment in state.payments) {
        totalNet += payment.netAmount;
        if (payment.status == 'pending') pendingCount++;
        if (payment.status == 'paid') paidCount++;
      }

      return Column(
        children: [
          // Summary
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildSummaryChip('Total', 'Rs ${totalNet.toStringAsFixed(0)}', Colors.blue),
                const SizedBox(width: 8),
                _buildSummaryChip('Pending', '$pendingCount', Colors.orange),
                const SizedBox(width: 8),
                _buildSummaryChip('Paid', '$paidCount', Colors.green),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _loadPayments(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: state.payments.length,
                addAutomaticKeepAlives: false,
                itemBuilder: (context, index) {
                  final payment = state.payments[index];
                  return SalaryPaymentCard(
                    key: ValueKey(payment.id),
                    payment: payment,
                    onProcess: payment.status == 'pending'
                        ? () => _processPayment(payment)
                        : null,
                    onTap: () => _showPaymentDetails(payment),
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox();
  }

  Widget _buildSummaryChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _processPayment(SalaryPayment payment) {
    context.push('/finance/salary-payments/${payment.id}/process');
  }

  void _showPaymentDetails(SalaryPayment payment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                payment.userName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                payment.monthYearString,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              _buildDetailCard('Earnings', [
                _buildAmountRow('Base Salary', payment.baseSalary),
                _buildAmountRow('Commission', payment.commission),
                _buildAmountRow('Incentive', payment.incentive),
                const Divider(),
                _buildAmountRow('Gross', payment.grossAmount, isBold: true),
              ]),
              const SizedBox(height: 16),
              _buildDetailCard('Deductions', [
                _buildAmountRow('Total Deductions', payment.deductions, isNegative: true),
              ]),
              const SizedBox(height: 16),
              _buildDetailCard('Net Pay', [
                _buildAmountRow('Net Amount', payment.netAmount, isBold: true, isHighlighted: true),
              ], color: Colors.green),
              const SizedBox(height: 16),
              _buildDetailCard('Status', [
                _buildInfoRow('Status', payment.status.toUpperCase()),
                if (payment.paymentMode != null)
                  _buildInfoRow('Payment Mode', payment.paymentMode!),
                if (payment.transactionRef != null)
                  _buildInfoRow('Transaction Ref', payment.transactionRef!),
                if (payment.paidAt != null)
                  _buildInfoRow('Paid At', _formatDate(payment.paidAt!)),
                if (payment.remarks != null)
                  _buildInfoRow('Remarks', payment.remarks!),
              ]),
              if (payment.status == 'pending') ...[
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _processPayment(payment);
                    },
                    icon: const Icon(Icons.payment),
                    label: const Text('Process Payment'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String title, List<Widget> children, {Color? color}) {
    return Card(
      color: color?.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color ?? Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildAmountRow(String label, double amount, {bool isBold = false, bool isNegative = false, bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '${isNegative ? "-" : ""}Rs ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : null,
              fontSize: isHighlighted ? 18 : null,
              color: isNegative ? Colors.red : (isHighlighted ? Colors.green[700] : null),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _generatePayroll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Payroll'),
        content: Text(
          'Generate payroll for ${_getMonthYearString()}?\n\n'
          'This will create salary payment records for all active employees.',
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
                    GeneratePayrollEvent(month: _selectedMonth, year: _selectedYear),
                  );
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  String _getMonthYearString() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_selectedMonth - 1]} $_selectedYear';
  }

  void _previousMonth() {
    setState(() {
      if (_selectedMonth == 1) {
        _selectedMonth = 12;
        _selectedYear--;
      } else {
        _selectedMonth--;
      }
    });
    _loadPayments();
  }

  void _nextMonth() {
    setState(() {
      if (_selectedMonth == 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else {
        _selectedMonth++;
      }
    });
    _loadPayments();
  }

  Future<void> _selectMonth() async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear, _selectedMonth),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDatePickerMode: DatePickerMode.year,
    );

    if (result != null) {
      setState(() {
        _selectedMonth = result.month;
        _selectedYear = result.year;
      });
      _loadPayments();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
