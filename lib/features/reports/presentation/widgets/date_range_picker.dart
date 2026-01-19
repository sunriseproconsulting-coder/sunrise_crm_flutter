import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';

class DateRangePicker extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final ValueChanged<DateTimeRange> onDateRangeChanged;

  const DateRangePicker({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.onDateRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return InkWell(
      onTap: () => _showDateRangePicker(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              '${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: startDate, end: endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: AppColors.primary,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDateRangeChanged(picked);
    }
  }
}

class QuickDateFilter extends StatelessWidget {
  final String selectedPeriod;
  final ValueChanged<String> onPeriodChanged;

  const QuickDateFilter({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodChanged,
  });

  static const periods = [
    {'key': 'today', 'label': 'Today'},
    {'key': 'week', 'label': 'This Week'},
    {'key': 'month', 'label': 'This Month'},
    {'key': 'quarter', 'label': 'This Quarter'},
    {'key': 'year', 'label': 'This Year'},
    {'key': 'custom', 'label': 'Custom'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: periods.map((period) {
          final isSelected = selectedPeriod == period['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(period['label']!),
              selected: isSelected,
              onSelected: (_) => onPeriodChanged(period['key']!),
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  static DateTimeRange getDateRangeForPeriod(String period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (period) {
      case 'today':
        return DateTimeRange(start: today, end: today);
      case 'week':
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        return DateTimeRange(start: startOfWeek, end: today);
      case 'month':
        final startOfMonth = DateTime(today.year, today.month, 1);
        return DateTimeRange(start: startOfMonth, end: today);
      case 'quarter':
        final quarterStart = DateTime(today.year, ((today.month - 1) ~/ 3) * 3 + 1, 1);
        return DateTimeRange(start: quarterStart, end: today);
      case 'year':
        final startOfYear = DateTime(today.year, 1, 1);
        return DateTimeRange(start: startOfYear, end: today);
      default:
        return DateTimeRange(
          start: today.subtract(const Duration(days: 30)),
          end: today,
        );
    }
  }
}
