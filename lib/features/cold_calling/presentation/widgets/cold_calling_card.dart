import 'package:flutter/material.dart';

import '../../domain/entities/cold_calling.dart';

class ColdCallingCard extends StatelessWidget {
  final ColdCallingData data;
  final VoidCallback? onTap;
  final VoidCallback? onCall;
  final VoidCallback? onLogCall;
  final bool isSelected;
  final ValueChanged<bool>? onSelect;

  const ColdCallingCard({
    super.key,
    required this.data,
    this.onTap,
    this.onCall,
    this.onLogCall,
    this.isSelected = false,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (onSelect != null)
                    Checkbox(
                      value: isSelected,
                      onChanged: (value) => onSelect?.call(value ?? false),
                    ),
                  CircleAvatar(
                    backgroundColor: _getStatusColor(data.status).withOpacity(0.1),
                    child: Text(
                      data.initials,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(data.status),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              data.phone,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(),
                ],
              ),
              if (data.societyName != null || data.flatNumber != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (data.societyName != null) ...[
                      Icon(Icons.apartment, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          data.societyName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    if (data.flatNumber != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Flat ${data.flatNumber}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (data.assignedToName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 14, color: Colors.blue[600]),
                    const SizedBox(width: 4),
                    Text(
                      'Assigned to ${data.assignedToName}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[600],
                      ),
                    ),
                  ],
                ),
              ],
              if (data.callOutcome != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      _getOutcomeIcon(data.callOutcome!),
                      size: 14,
                      color: _getOutcomeColor(data.callOutcome!),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      CallOutcome.getDisplayName(data.callOutcome!),
                      style: TextStyle(
                        fontSize: 12,
                        color: _getOutcomeColor(data.callOutcome!),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (data.calledAt != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        'on ${_formatDate(data.calledAt!)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (onCall != null || onLogCall != null) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    if (onCall != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCall,
                          icon: const Icon(Icons.phone, size: 18),
                          label: const Text('Call'),
                        ),
                      ),
                    if (onCall != null && onLogCall != null) const SizedBox(width: 12),
                    if (onLogCall != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onLogCall,
                          icon: const Icon(Icons.edit_note, size: 18),
                          label: const Text('Log Call'),
                        ),
                      ),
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
    final color = _getStatusColor(data.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        data.status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'assigned':
        return Colors.blue;
      case 'called':
        return Colors.green;
      case 'converted':
        return Colors.purple;
      case 'do_not_call':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getOutcomeIcon(String outcome) {
    switch (outcome) {
      case 'interested':
        return Icons.thumb_up;
      case 'not_interested':
        return Icons.thumb_down;
      case 'callback':
        return Icons.schedule;
      case 'no_answer':
        return Icons.phone_missed;
      case 'wrong_number':
        return Icons.error_outline;
      case 'do_not_call':
        return Icons.block;
      default:
        return Icons.call;
    }
  }

  Color _getOutcomeColor(String outcome) {
    switch (outcome) {
      case 'interested':
        return Colors.green;
      case 'not_interested':
        return Colors.red;
      case 'callback':
        return Colors.orange;
      case 'no_answer':
        return Colors.grey;
      case 'wrong_number':
        return Colors.amber;
      case 'do_not_call':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
