import 'package:flutter/material.dart';

import '../../domain/entities/finance.dart';

class SalaryConfigCard extends StatelessWidget {
  final SalaryConfig config;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const SalaryConfigCard({
    super.key,
    required this.config,
    this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          config.userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildPaymentTypeBadge(),
                      ],
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onEdit,
                    ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      'Base Salary',
                      'Rs ${config.baseSalary.toStringAsFixed(0)}',
                    ),
                  ),
                  if (config.commissionRate != null)
                    Expanded(
                      child: _buildInfoItem(
                        'Commission',
                        '${config.commissionRate}%',
                      ),
                    ),
                ],
              ),
              if (config.targetAmount != null || config.incentiveRate != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      if (config.targetAmount != null)
                        Expanded(
                          child: _buildInfoItem(
                            'Target',
                            'Rs ${config.targetAmount!.toStringAsFixed(0)}',
                          ),
                        ),
                      if (config.incentiveRate != null)
                        Expanded(
                          child: _buildInfoItem(
                            'Incentive',
                            '${config.incentiveRate}%',
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Effective from: ${_formatDate(config.effectiveFrom)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  _buildStatusBadge(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentTypeBadge() {
    final isFixed = config.paymentType == 'fixed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isFixed ? Colors.blue.withOpacity(0.1) : Colors.purple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        config.paymentType.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isFixed ? Colors.blue : Colors.purple,
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isActive = config.status == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        config.status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isActive ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class SalaryPaymentCard extends StatelessWidget {
  final SalaryPayment payment;
  final VoidCallback? onProcess;
  final VoidCallback? onTap;

  const SalaryPaymentCard({
    super.key,
    required this.payment,
    this.onProcess,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          payment.userName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          payment.monthYearString,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(child: _buildAmountItem('Base', payment.baseSalary)),
                  Expanded(child: _buildAmountItem('Commission', payment.commission)),
                  Expanded(child: _buildAmountItem('Incentive', payment.incentive)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildAmountItem(
                      'Deductions',
                      payment.deductions,
                      isNegative: true,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: _buildAmountItem(
                      'Net Amount',
                      payment.netAmount,
                      isHighlighted: true,
                    ),
                  ),
                ],
              ),
              if (payment.status == 'pending' && onProcess != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onProcess,
                    icon: const Icon(Icons.payment),
                    label: const Text('Process Payment'),
                  ),
                ),
              ],
              if (payment.paidAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 16, color: Colors.green[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Paid on ${_formatDate(payment.paidAt!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green[600],
                      ),
                    ),
                    if (payment.paymentMode != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        'via ${payment.paymentMode}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    switch (payment.status) {
      case 'paid':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        payment.status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildAmountItem(String label, double amount, {bool isNegative = false, bool isHighlighted = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${isNegative ? "-" : ""}Rs ${amount.toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: isHighlighted ? 16 : 13,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
            color: isNegative ? Colors.red : (isHighlighted ? Colors.green[700] : null),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
