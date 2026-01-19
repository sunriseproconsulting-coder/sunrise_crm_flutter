import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/activity.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ActivityCard({
    super.key,
    required this.activity,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSystemActivity = activity.isSystemActivity;

    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildTypeIcon(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity.displayType,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: isSystemActivity ? FontWeight.w500 : FontWeight.w600,
                            fontStyle: isSystemActivity ? FontStyle.italic : FontStyle.normal,
                            color: isSystemActivity ? Colors.grey[600] : null,
                          ),
                        ),
                        if (!isSystemActivity)
                          Text(
                            activity.leadName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onDelete != null && !isSystemActivity)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      iconSize: 18,
                      color: Colors.grey,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
              if (activity.notes != null && activity.notes!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  activity.notes!,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  if (activity.type == ActivityType.call) ...[
                    if (activity.displayOutcome != null) ...[
                      _buildInfoChip(
                        context,
                        activity.displayOutcome!,
                        _getOutcomeColor(activity.outcome),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (activity.displayDuration != null)
                      _buildInfoChip(
                        context,
                        activity.displayDuration!,
                        AppColors.info,
                      ),
                  ],
                  if (activity.hasLocation) ...[
                    Icon(
                      Icons.location_on,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        activity.location ?? 'Location recorded',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  if (activity.hasImages)
                    Row(
                      children: [
                        Icon(
                          Icons.photo,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${activity.images!.length} photos',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  const Spacer(),
                  Text(
                    timeago.format(activity.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (activity.createdByName != null) ...[
                const SizedBox(height: 6),
                Text(
                  'by ${activity.createdByName}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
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

    switch (activity.type) {
      case ActivityType.call:
        icon = Icons.phone;
        color = AppColors.success;
        break;
      case ActivityType.whatsapp:
        icon = Icons.chat;
        color = const Color(0xFF25D366);
        break;
      case ActivityType.sms:
        icon = Icons.sms;
        color = AppColors.info;
        break;
      case ActivityType.email:
        icon = Icons.email;
        color = AppColors.primary;
        break;
      case ActivityType.siteVisit:
        icon = Icons.location_on;
        color = AppColors.warning;
        break;
      case ActivityType.meeting:
        icon = Icons.people;
        color = AppColors.secondary;
        break;
      case ActivityType.note:
        icon = Icons.note;
        color = Colors.grey;
        break;
      // System activity types - use gray icons
      case ActivityType.leadCreated:
        icon = Icons.add_circle_outline;
        color = Colors.grey;
        break;
      case ActivityType.leadAssigned:
        icon = Icons.person_add_outlined;
        color = Colors.grey;
        break;
      case ActivityType.statusChange:
        icon = Icons.swap_horiz;
        color = Colors.grey;
        break;
      case ActivityType.priorityChange:
        icon = Icons.flag_outlined;
        color = Colors.grey;
        break;
      default:
        icon = Icons.more_horiz;
        color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _buildInfoChip(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getOutcomeColor(String? outcome) {
    switch (outcome) {
      case CallOutcome.connected:
      case CallOutcome.interested:
        return AppColors.success;
      case CallOutcome.noAnswer:
      case CallOutcome.busy:
        return AppColors.warning;
      case CallOutcome.wrongNumber:
      case CallOutcome.notInterested:
        return AppColors.error;
      case CallOutcome.callbackRequested:
        return AppColors.info;
      default:
        return Colors.grey;
    }
  }
}
