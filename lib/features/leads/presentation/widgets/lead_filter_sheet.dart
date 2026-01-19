import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/lead.dart';

/// Simple user data class for filter dropdown
class FilterUser {
  final int id;
  final String name;

  const FilterUser({required this.id, required this.name});
}

class LeadFilterSheet extends StatefulWidget {
  final LeadFilter? initialFilter;
  final Function(LeadFilter) onApply;
  final VoidCallback onClear;
  final List<FilterUser> users;

  const LeadFilterSheet({
    super.key,
    this.initialFilter,
    required this.onApply,
    required this.onClear,
    this.users = const [],
  });

  @override
  State<LeadFilterSheet> createState() => _LeadFilterSheetState();
}

class _LeadFilterSheetState extends State<LeadFilterSheet> {
  late String? _selectedStatus;
  late String? _selectedPriority;
  late String? _selectedSource;
  late int? _selectedUserId;
  late bool? _isFavorite;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialFilter?.status;
    _selectedPriority = widget.initialFilter?.priority;
    _selectedSource = widget.initialFilter?.source;
    _selectedUserId = widget.initialFilter?.assignedTo;
    _isFavorite = widget.initialFilter?.isFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Leads',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  widget.onClear();
                  Navigator.pop(context);
                },
                child: const Text('Clear All'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Status'),
                  _buildStatusChips(),
                  const SizedBox(height: 20),
                  _buildSectionTitle('Priority'),
                  _buildPriorityChips(),
                  const SizedBox(height: 20),
                  if (widget.users.isNotEmpty) ...[
                    _buildSectionTitle('Assigned To'),
                    _buildUserDropdown(),
                    const SizedBox(height: 20),
                  ],
                  _buildSectionTitle('Source'),
                  _buildSourceDropdown(),
                  const SizedBox(height: 20),
                  _buildFavoriteSwitch(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _applyFilters,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
    );
  }

  Widget _buildStatusChips() {
    // Filter out 'converted' and 'lost' as they are hidden from non-admin users
    final visibleStatuses = LeadStatus.values
        .where((s) => s != 'converted' && s != 'lost')
        .toList();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: visibleStatuses.map((status) {
        final isSelected = _selectedStatus == status;
        final displayName = LeadStatus.displayNames[status] ?? status;
        return FilterChip(
          label: Text(displayName),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedStatus = selected ? status : null;
            });
          },
          selectedColor: AppColors.primary.withValues(alpha: 0.2),
          checkmarkColor: AppColors.primary,
        );
      }).toList(),
    );
  }

  Widget _buildPriorityChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: LeadPriority.values.map((priority) {
        final isSelected = _selectedPriority == priority;
        Color chipColor;
        switch (priority) {
          case 'hot':
            chipColor = AppColors.error;
            break;
          case 'warm':
            chipColor = AppColors.warning;
            break;
          default:
            chipColor = AppColors.info;
        }

        return FilterChip(
          label: Text(priority.toUpperCase()),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedPriority = selected ? priority : null;
            });
          },
          selectedColor: chipColor.withValues(alpha: 0.2),
          checkmarkColor: chipColor,
          avatar: isSelected
              ? null
              : Icon(
                  priority == 'hot'
                      ? Icons.whatshot
                      : priority == 'warm'
                          ? Icons.wb_sunny
                          : Icons.ac_unit,
                  size: 16,
                  color: chipColor,
                ),
        );
      }).toList(),
    );
  }

  Widget _buildUserDropdown() {
    return DropdownButtonFormField<int?>(
      value: _selectedUserId,
      decoration: const InputDecoration(
        hintText: 'Select user',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text('All Users'),
        ),
        ...widget.users.map((user) {
          return DropdownMenuItem<int?>(
            value: user.id,
            child: Text(user.name),
          );
        }),
      ],
      onChanged: (value) {
        setState(() {
          _selectedUserId = value;
        });
      },
    );
  }

  Widget _buildSourceDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSource,
      decoration: const InputDecoration(
        hintText: 'Select source',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem<String>(
          value: null,
          child: Text('All Sources'),
        ),
        ...LeadSource.values.map((source) {
          return DropdownMenuItem<String>(
            value: source,
            child: Text(source),
          );
        }),
      ],
      onChanged: (value) {
        setState(() {
          _selectedSource = value;
        });
      },
    );
  }

  Widget _buildFavoriteSwitch() {
    return SwitchListTile(
      title: const Text('Favorites Only'),
      value: _isFavorite ?? false,
      onChanged: (value) {
        setState(() {
          _isFavorite = value ? true : null;
        });
      },
      contentPadding: EdgeInsets.zero,
    );
  }

  void _applyFilters() {
    final filter = LeadFilter(
      status: _selectedStatus,
      priority: _selectedPriority,
      source: _selectedSource,
      assignedTo: _selectedUserId,
      isFavorite: _isFavorite,
    );

    widget.onApply(filter);
    Navigator.pop(context);
  }
}
