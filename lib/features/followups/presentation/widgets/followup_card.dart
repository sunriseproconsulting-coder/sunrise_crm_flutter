import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../domain/entities/followup.dart';

class FollowupCard extends StatelessWidget {
  final Followup followup;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onSnooze;
  final VoidCallback? onCancel;
  final VoidCallback? onCall;

  const FollowupCard({
    super.key,
    required this.followup,
    this.onTap,
    this.onComplete,
    this.onSnooze,
    this.onCancel,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdue = followup.isOverdue;
    final isCompleted = followup.status == FollowupStatus.completed;
    final isCancelled = followup.status == FollowupStatus.cancelled;

    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        elevation: isOverdue ? 3 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isOverdue
            ? BorderSide(color: Colors.red.shade300, width: 1.5)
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
              // Header row
              Row(
                children: [
                  _buildTypeIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          followup.leadName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: isCompleted || isCancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (followup.leadPhone != null)
                          Text(
                            followup.leadPhone!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _buildStatusChip(context),
                ],
              ),

              const SizedBox(height: 12),

              // Time info
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: isOverdue ? Colors.red : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatScheduledTime(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOverdue ? Colors.red : theme.colorScheme.onSurfaceVariant,
                      fontWeight: isOverdue ? FontWeight.w600 : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  _buildPriorityChip(context),
                ],
              ),

              // Notes
              if (followup.notes != null && followup.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  followup.notes!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              // Completion notes
              if (followup.completionNotes != null && followup.completionNotes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: Colors.green.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          followup.completionNotes!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.green.shade700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Action buttons (only for pending follow-ups)
              if (!isCompleted && !isCancelled) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (onComplete != null)
                      _buildActionButton(
                        context,
                        icon: Icons.check_circle_outline,
                        label: 'Complete',
                        color: Colors.green,
                        onTap: onComplete!,
                      ),
                    if (onSnooze != null) ...[
                      const SizedBox(width: 8),
                      _buildActionButton(
                        context,
                        icon: Icons.snooze,
                        label: 'Snooze',
                        color: Colors.orange,
                        onTap: onSnooze!,
                      ),
                    ],
                    if (onCall != null && followup.leadPhone != null) ...[
                      const SizedBox(width: 8),
                      _buildActionButton(
                        context,
                        icon: Icons.phone,
                        label: 'Call',
                        color: theme.colorScheme.primary,
                        onTap: onCall!,
                      ),
                    ],
                    const Spacer(),
                    if (onCancel != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: onCancel,
                        tooltip: 'Cancel',
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.red.shade400,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildTypeIcon() {
    IconData icon;
    Color color;

    switch (followup.type) {
      case FollowupType.call:
        icon = Icons.phone;
        color = Colors.blue;
        break;
      case FollowupType.meeting:
        icon = Icons.people;
        color = Colors.purple;
        break;
      case FollowupType.siteVisit:
        icon = Icons.location_on;
        color = Colors.green;
        break;
      case FollowupType.email:
        icon = Icons.email;
        color = Colors.orange;
        break;
      case FollowupType.whatsapp:
        icon = Icons.chat;
        color = Colors.teal;
        break;
      default:
        icon = Icons.event;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color color;
    String label;

    switch (followup.status) {
      case FollowupStatus.completed:
        color = Colors.green;
        label = 'Completed';
        break;
      case FollowupStatus.cancelled:
        color = Colors.grey;
        label = 'Cancelled';
        break;
      case FollowupStatus.snoozed:
        color = Colors.orange;
        label = 'Snoozed';
        break;
      default:
        if (followup.isOverdue) {
          color = Colors.red;
          label = 'Overdue';
        } else if (followup.isToday) {
          color = Colors.blue;
          label = 'Today';
        } else {
          color = Colors.grey;
          label = 'Pending';
        }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPriorityChip(BuildContext context) {
    Color color;
    String label;

    switch (followup.priority) {
      case FollowupPriority.high:
        color = Colors.red;
        label = 'High';
        break;
      case FollowupPriority.medium:
        color = Colors.orange;
        label = 'Medium';
        break;
      case FollowupPriority.low:
        color = Colors.green;
        label = 'Low';
        break;
      default:
        color = Colors.grey;
        label = followup.priority;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatScheduledTime() {
    final now = DateTime.now();
    final scheduled = followup.scheduledAt;
    final difference = scheduled.difference(now);

    if (followup.isOverdue) {
      return 'Overdue by ${timeago.format(scheduled, allowFromNow: true)}';
    }

    if (followup.isToday) {
      return 'Today at ${DateFormat.jm().format(scheduled)}';
    }

    if (difference.inDays == 1) {
      return 'Tomorrow at ${DateFormat.jm().format(scheduled)}';
    }

    if (difference.inDays < 7) {
      return '${DateFormat.EEEE().format(scheduled)} at ${DateFormat.jm().format(scheduled)}';
    }

    return DateFormat('MMM d, y').add_jm().format(scheduled);
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
