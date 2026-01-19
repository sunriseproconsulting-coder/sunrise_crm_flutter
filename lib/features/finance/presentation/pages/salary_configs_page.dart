import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/finance.dart';
import '../bloc/finance_bloc.dart';
import '../bloc/finance_event.dart';
import '../bloc/finance_state.dart';
import '../widgets/salary_card.dart';

class SalaryConfigsPage extends StatefulWidget {
  const SalaryConfigsPage({super.key});

  @override
  State<SalaryConfigsPage> createState() => _SalaryConfigsPageState();
}

class _SalaryConfigsPageState extends State<SalaryConfigsPage> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  void _loadConfigs() {
    context.read<FinanceBloc>().add(
          LoadSalaryConfigs(FinanceFilter(status: _statusFilter)),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salary Configurations'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _statusFilter = value == 'all' ? null : value;
              });
              _loadConfigs();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All')),
              const PopupMenuItem(value: 'active', child: Text('Active')),
              const PopupMenuItem(value: 'inactive', child: Text('Inactive')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/finance/salary-configs/create'),
        icon: const Icon(Icons.add),
        label: const Text('Add Config'),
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
            _loadConfigs();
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
          if (state is SalaryConfigsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SalaryConfigsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadConfigs,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is SalaryConfigsLoaded) {
            if (state.configs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.settings_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No salary configurations found',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/finance/salary-configs/create'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Configuration'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async => _loadConfigs(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: state.configs.length,
                itemBuilder: (context, index) {
                  final config = state.configs[index];
                  return SalaryConfigCard(
                    key: ValueKey(config.id),
                    config: config,
                    onTap: () => _showConfigDetails(config),
                    onEdit: () => _editConfig(config),
                  );
                },
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  void _showConfigDetails(SalaryConfig config) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    child: Text(
                      config.userName.isNotEmpty
                          ? config.userName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          config.userName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Payment Type: ${config.paymentType.toUpperCase()}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildDetailRow('Base Salary', 'Rs ${config.baseSalary.toStringAsFixed(0)}'),
              if (config.commissionRate != null)
                _buildDetailRow('Commission Rate', '${config.commissionRate}%'),
              if (config.targetAmount != null)
                _buildDetailRow('Target Amount', 'Rs ${config.targetAmount!.toStringAsFixed(0)}'),
              if (config.incentiveRate != null)
                _buildDetailRow('Incentive Rate', '${config.incentiveRate}%'),
              _buildDetailRow('Status', config.status.toUpperCase()),
              _buildDetailRow('Effective From', _formatDate(config.effectiveFrom)),
              if (config.effectiveTo != null)
                _buildDetailRow('Effective To', _formatDate(config.effectiveTo!)),
              _buildDetailRow('Created', _formatDate(config.createdAt)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _editConfig(SalaryConfig config) {
    // Navigate to edit page or show edit dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon')),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
