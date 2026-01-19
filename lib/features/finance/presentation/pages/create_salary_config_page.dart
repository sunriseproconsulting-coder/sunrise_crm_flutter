import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/finance_bloc.dart';
import '../bloc/finance_event.dart';
import '../bloc/finance_state.dart';

class CreateSalaryConfigPage extends StatefulWidget {
  const CreateSalaryConfigPage({super.key});

  @override
  State<CreateSalaryConfigPage> createState() => _CreateSalaryConfigPageState();
}

class _CreateSalaryConfigPageState extends State<CreateSalaryConfigPage> {
  final _formKey = GlobalKey<FormState>();
  final _baseSalaryController = TextEditingController();
  final _commissionRateController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _incentiveRateController = TextEditingController();

  int? _selectedUserId;
  String _paymentType = 'fixed';
  DateTime _effectiveFrom = DateTime.now();

  // Mock user list - in production this would come from UserBloc
  final List<Map<String, dynamic>> _users = [
    {'id': 1, 'name': 'John Doe'},
    {'id': 2, 'name': 'Jane Smith'},
    {'id': 3, 'name': 'Bob Wilson'},
  ];

  @override
  void dispose() {
    _baseSalaryController.dispose();
    _commissionRateController.dispose();
    _targetAmountController.dispose();
    _incentiveRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Salary Config'),
      ),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is SalaryConfigCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Salary configuration created successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is SalaryConfigCreateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is SalaryConfigCreating;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // User selection
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Employee',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int>(
                          value: _selectedUserId,
                          decoration: const InputDecoration(
                            labelText: 'Select Employee *',
                            border: OutlineInputBorder(),
                          ),
                          items: _users.map((user) {
                            return DropdownMenuItem<int>(
                              value: user['id'],
                              child: Text(user['name']),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedUserId = value);
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select an employee';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Payment type
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Payment Type',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment<String>(
                              value: 'fixed',
                              label: Text('Fixed'),
                              icon: Icon(Icons.attach_money),
                            ),
                            ButtonSegment<String>(
                              value: 'commission',
                              label: Text('Commission'),
                              icon: Icon(Icons.percent),
                            ),
                            ButtonSegment<String>(
                              value: 'hybrid',
                              label: Text('Hybrid'),
                              icon: Icon(Icons.merge),
                            ),
                          ],
                          selected: {_paymentType},
                          onSelectionChanged: (selection) {
                            setState(() => _paymentType = selection.first);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Salary details
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Salary Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _baseSalaryController,
                          decoration: const InputDecoration(
                            labelText: 'Base Salary *',
                            prefixText: 'Rs ',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter base salary';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        if (_paymentType != 'fixed') ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _commissionRateController,
                            decoration: const InputDecoration(
                              labelText: 'Commission Rate',
                              suffixText: '%',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _targetAmountController,
                            decoration: const InputDecoration(
                              labelText: 'Target Amount',
                              prefixText: 'Rs ',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _incentiveRateController,
                            decoration: const InputDecoration(
                              labelText: 'Incentive Rate',
                              suffixText: '%',
                              border: OutlineInputBorder(),
                              helperText: 'Extra incentive on exceeding target',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Effective date
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Effective Date',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _effectiveFrom,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() => _effectiveFrom = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Effective From *',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_effectiveFrom.day}/${_effectiveFrom.month}/${_effectiveFrom.year}',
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
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitForm,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create Configuration'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final baseSalary = double.parse(_baseSalaryController.text);
    final commissionRate = _commissionRateController.text.isNotEmpty
        ? double.parse(_commissionRateController.text)
        : null;
    final targetAmount = _targetAmountController.text.isNotEmpty
        ? double.parse(_targetAmountController.text)
        : null;
    final incentiveRate = _incentiveRateController.text.isNotEmpty
        ? double.parse(_incentiveRateController.text)
        : null;

    context.read<FinanceBloc>().add(
          CreateSalaryConfigEvent(
            userId: _selectedUserId!,
            paymentType: _paymentType,
            baseSalary: baseSalary,
            commissionRate: commissionRate,
            targetAmount: targetAmount,
            incentiveRate: incentiveRate,
            effectiveFrom: _effectiveFrom,
          ),
        );
  }
}
