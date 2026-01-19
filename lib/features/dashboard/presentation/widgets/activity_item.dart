import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/dashboard_stats.dart';

/// Activity item widget for recent activities list with timeline visualization
class ActivityItem extends StatelessWidget {
  final RecentActivity activity;
  final VoidCallback? onTap;
  final bool isFirst;
  final bool isLast;

  const ActivityItem({
    super.key,
    required this.activity,
    this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activityColor = _getActivityColor();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator column - fixed width, no IntrinsicHeight needed
          SizedBox(
            width: 40.w,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top connecting line
                Container(
                  width: 2.w,
                  height: 6.h,
                  color: isFirst
                      ? Colors.transparent
                      : (isDark ? Colors.grey[700] : Colors.grey[300]),
                ),
                // Activity icon circle
                Container(
                  width: 30.w,
                  height: 30.w,
                  decoration: BoxDecoration(
                    color: activityColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: activityColor,
                      width: 1.5.w,
                    ),
                  ),
                  child: Icon(
                    _getActivityIcon(),
                    size: 14.sp,
                    color: activityColor,
                  ),
                ),
                // Bottom connecting line - fixed height instead of Expanded
                if (!isLast)
                  Container(
                    width: 2.w,
                    height: 60.h,
                    color: isDark ? Colors.grey[700] : Colors.grey[300],
                  ),
              ],
            ),
          ),
            SizedBox(width: 6.w),
            // Activity content card
            Expanded(
              child: Container(
                margin: EdgeInsets.only(bottom: 6.h),
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : AppColors.cardLight,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Activity type + time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: activityColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            _getActivityTitle(),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: activityColor,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 11.sp,
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiaryLight,
                            ),
                            SizedBox(width: 3.w),
                            Text(
                              activity.timeAgo,
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: isDark
                                    ? AppColors.textTertiaryDark
                                    : AppColors.textTertiaryLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Lead name
                    if (activity.leadName != null) ...[
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 13.sp,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              activity.leadName!,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    // Description
                    if (activity.description.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        activity.description,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    // User who performed
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 9.r,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          child: Text(
                            activity.userName.isNotEmpty
                                ? activity.userName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        SizedBox(width: 5.w),
                        Text(
                          activity.userName,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiaryLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getActivityTitle() {
    switch (activity.type.toLowerCase()) {
      case 'call':
        return 'Phone Call';
      case 'whatsapp':
        return 'WhatsApp Message';
      case 'sms':
        return 'SMS Sent';
      case 'email':
        return 'Email Sent';
      case 'meeting':
        return 'Meeting';
      case 'site_visit':
        return 'Site Visit';
      case 'note':
        return 'Note Added';
      case 'status_change':
        return 'Status Changed';
      case 'lead_created':
        return 'Lead Created';
      case 'followup':
        return 'Follow-up Scheduled';
      case 'followup_completed':
        return 'Follow-up Completed';
      default:
        return activity.type.replaceAll('_', ' ').toUpperCase();
    }
  }

  IconData _getActivityIcon() {
    switch (activity.type.toLowerCase()) {
      case 'call':
        return Icons.phone_outlined;
      case 'whatsapp':
        return Icons.chat_outlined;
      case 'sms':
        return Icons.sms_outlined;
      case 'email':
        return Icons.email_outlined;
      case 'meeting':
        return Icons.people_outlined;
      case 'site_visit':
        return Icons.location_on_outlined;
      case 'note':
        return Icons.note_outlined;
      case 'status_change':
        return Icons.swap_horiz_outlined;
      case 'lead_created':
        return Icons.person_add_outlined;
      case 'followup':
        return Icons.schedule_outlined;
      case 'followup_completed':
        return Icons.check_circle_outlined;
      default:
        return Icons.info_outlined;
    }
  }

  Color _getActivityColor() {
    switch (activity.type.toLowerCase()) {
      case 'call':
        return AppColors.secondary;
      case 'whatsapp':
        return AppColors.success;
      case 'sms':
        return AppColors.info;
      case 'email':
        return AppColors.warning;
      case 'meeting':
        return AppColors.primary;
      case 'site_visit':
        return AppColors.error;
      case 'note':
        return AppColors.textSecondaryLight;
      case 'status_change':
        return AppColors.accent;
      case 'lead_created':
        return AppColors.success;
      case 'followup':
        return AppColors.warning;
      case 'followup_completed':
        return AppColors.success;
      default:
        return AppColors.secondary;
    }
  }
}
