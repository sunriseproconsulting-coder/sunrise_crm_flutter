import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/query.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';

class RaiseQueryPage extends StatefulWidget {
  final int leadId;
  final String? leadName;

  const RaiseQueryPage({
    super.key,
    required this.leadId,
    this.leadName,
  });

  @override
  State<RaiseQueryPage> createState() => _RaiseQueryPageState();
}

class _RaiseQueryPageState extends State<RaiseQueryPage> {
  final _formKey = GlobalKey<FormState>();
  final _queryController = TextEditingController();
  String _selectedPriority = 'medium';
  String? _selectedCategory;

  final List<String> _categories = [
    'Pricing',
    'Documentation',
    'Site Visit',
    'Loan/Finance',
    'Legal',
    'Technical',
    'Other',
  ];

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<QueryBloc, QueryState>(
      listener: (context, state) {
        if (state is QueryOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is QueryError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Raise Query'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.leadName != null)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.person, color: AppColors.primary),
                    ),
                    title: const Text('Lead'),
                    subtitle: Text(
                      widget.leadName!,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              _buildSectionTitle('Query Details'),
              const SizedBox(height: 12),
              TextFormField(
                controller: _queryController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Query *',
                  hintText: 'Describe your query in detail...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your query';
                  }
                  if (value.trim().length < 10) {
                    return 'Query should be at least 10 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Priority'),
              const SizedBox(height: 12),
              _buildPrioritySelector(),
              const SizedBox(height: 24),
              _buildSectionTitle('Category (Optional)'),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Select Category',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Select a category'),
                  ),
                  ..._categories.map(
                    (cat) => DropdownMenuItem(
                      value: cat.toLowerCase(),
                      child: Text(cat),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
              ),
              const SizedBox(height: 32),
              BlocBuilder<QueryBloc, QueryState>(
                builder: (context, state) {
                  final isLoading = state is QueryOperationInProgress;
                  return ElevatedButton(
                    onPressed: isLoading ? null : _submitQuery,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Raise Query'),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: QueryPriority.values.map((priority) {
        final isSelected = _selectedPriority == priority;
        Color color;
        IconData icon;

        switch (priority) {
          case 'high':
            color = AppColors.error;
            icon = Icons.arrow_upward;
            break;
          case 'medium':
            color = AppColors.warning;
            icon = Icons.remove;
            break;
          default:
            color = AppColors.info;
            icon = Icons.arrow_downward;
        }

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedPriority = priority),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(icon, color: isSelected ? color : Colors.grey),
                    const SizedBox(height: 4),
                    Text(
                      priority.toUpperCase(),
                      style: TextStyle(
                        color: isSelected ? color : Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _submitQuery() {
    if (_formKey.currentState!.validate()) {
      context.read<QueryBloc>().add(
            RaiseQueryEvent(
              leadId: widget.leadId,
              queryText: _queryController.text.trim(),
              priority: _selectedPriority,
              category: _selectedCategory,
            ),
          );
    }
  }
}
