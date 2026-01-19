import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/finance.dart';
import '../bloc/finance_bloc.dart';
import '../bloc/finance_event.dart';
import '../bloc/finance_state.dart';

class CreateRecurringExpensePage extends StatefulWidget {
  const CreateRecurringExpensePage({super.key});

  @override
  State<CreateRecurringExpensePage> createState() => _CreateRecurringExpensePageState();
}

class _CreateRecurringExpensePageState extends State<CreateRecurringExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  int? _selectedCategoryId;
  String _frequency = 'monthly';
  int _dayOfMonth = 1;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  List<ExpenseCategory> _categories = [];

  @override
  void initState() {
    super.initState();
    context.read<FinanceBloc>().add(const LoadExpenseCategories());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Recurring Expense'),
      ),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is ExpenseCategoriesLoaded) {
            setState(() {
              _categories = state.categories;
            });
          }
          if (state is RecurringExpenseCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Recurring expense created successfully'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is RecurringExpenseCreateError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is RecurringExpenseCreating;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Basic Info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Expense Details',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Title *',
                            border: OutlineInputBorder(),
                            hintText: 'e.g., Office Rent, Internet Bill',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a title';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                            border: OutlineInputBorder(),
                            hintText: 'Enter description (optional)',
                          ),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Category and Amount
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Category & Amount',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(
                            labelText: 'Category *',
                            border: OutlineInputBorder(),
                          ),
                          items: _categories
                              .where((c) => c.isActive)
                              .map((category) {
                            return DropdownMenuItem<int>(
                              value: category.id,
                              child: Row(
                                children: [
                                  Icon(
                                    _getCategoryIcon(category.icon),
                                    size: 20,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(category.name),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedCategoryId = value);
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a category';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Amount *',
                            prefixText: 'Rs ',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter the amount';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Please enter a valid amount';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Schedule
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Schedule',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text('Frequency'),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment<String>(
                              value: 'weekly',
                              label: Text('Weekly'),
                            ),
                            ButtonSegment<String>(
                              value: 'monthly',
                              label: Text('Monthly'),
                            ),
                            ButtonSegment<String>(
                              value: 'yearly',
                              label: Text('Yearly'),
                            ),
                          ],
                          selected: {_frequency},
                          onSelectionChanged: (selection) {
                            setState(() => _frequency = selection.first);
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _frequency == 'weekly'
                                    ? 'Day of Week'
                                    : _frequency == 'monthly'
                                        ? 'Day of Month'
                                        : 'Day',
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: DropdownButtonFormField<int>(
                                value: _dayOfMonth,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: List.generate(
                                  _frequency == 'weekly' ? 7 : 28,
                                  (index) => DropdownMenuItem<int>(
                                    value: index + 1,
                                    child: Text('${index + 1}'),
                                  ),
                                ),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _dayOfMonth = value);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Duration
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Duration',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                            );
                            if (date != null) {
                              setState(() => _startDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Start Date *',
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(
                              '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _endDate ?? _startDate.add(const Duration(days: 365)),
                              firstDate: _startDate,
                              lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            );
                            setState(() => _endDate = date);
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'End Date (optional)',
                              border: const OutlineInputBorder(),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_endDate != null)
                                    IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        setState(() => _endDate = null);
                                      },
                                    ),
                                  const Icon(Icons.calendar_today),
                                  const SizedBox(width: 12),
                                ],
                              ),
                            ),
                            child: Text(
                              _endDate != null
                                  ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                                  : 'No end date (ongoing)',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Leave empty for an ongoing recurring expense',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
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
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.repeat),
                    label: Text(
                      isLoading ? 'Creating...' : 'Create Recurring Expense',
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

  IconData _getCategoryIcon(String? iconName) {
    switch (iconName) {
      case 'office':
        return Icons.business;
      case 'travel':
        return Icons.flight;
      case 'food':
        return Icons.restaurant;
      case 'utilities':
        return Icons.bolt;
      case 'marketing':
        return Icons.campaign;
      case 'software':
        return Icons.computer;
      case 'rent':
        return Icons.home;
      case 'salary':
        return Icons.payment;
      default:
        return Icons.category;
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.parse(_amountController.text);

    context.read<FinanceBloc>().add(
          CreateRecurringExpenseEvent(
            categoryId: _selectedCategoryId!,
            title: _titleController.text,
            description: _descriptionController.text.isNotEmpty
                ? _descriptionController.text
                : null,
            amount: amount,
            frequency: _frequency,
            dayOfMonth: _dayOfMonth,
            startDate: _startDate,
            endDate: _endDate,
          ),
        );
  }
}
