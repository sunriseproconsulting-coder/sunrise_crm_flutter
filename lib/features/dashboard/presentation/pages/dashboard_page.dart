import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/notification_bell.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../routes/app_router.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/activity_item.dart';
import '../widgets/quick_action_button.dart';
import 'main_shell.dart';

/// Dashboard page with real API data
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // Only load if no data exists (smart loading)
    final currentState = context.read<DashboardBloc>().state;
    if (currentState is! DashboardLoaded) {
      context.read<DashboardBloc>().add(const DashboardLoadRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            MainShellScope.of(context)?.openDrawer();
          },
        ),
        title: const Text('SunrisePro'),
        actions: const [
          NotificationBell(),
        ],
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        // Only rebuild when authentication status changes
        buildWhen: (previous, current) {
          if (previous is AuthAuthenticated && current is AuthAuthenticated) {
            return previous.user.id != current.user.id;
          }
          return previous.runtimeType != current.runtimeType;
        },
        builder: (context, authState) {
          if (authState is! AuthAuthenticated) {
            return AppLoading.centered;
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<DashboardBloc>().add(const DashboardRefreshRequested());
            },
            child: BlocBuilder<DashboardBloc, DashboardState>(
              // Only rebuild when dashboard data actually changes
              buildWhen: (previous, current) {
                if (previous is DashboardLoaded && current is DashboardLoaded) {
                  return previous.stats != current.stats ||
                      previous.recentActivities != current.recentActivities ||
                      previous.isRefreshing != current.isRefreshing;
                }
                return true;
              },
              builder: (context, state) {
                if (state is DashboardLoading) {
                  return _buildDashboardSkeleton(context, authState.user.name, isDark);
                }

                if (state is DashboardError) {
                  return _buildErrorState(context, state.message, isDark);
                }

                if (state is DashboardLoaded) {
                  return _buildDashboardContent(
                    context,
                    authState.user.name,
                    state,
                    isDark,
                  );
                }

                // Initial state - show loading
                return AppLoading.centered;
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    String userName,
    DashboardLoaded state,
    bool isDark,
  ) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          _buildWelcomeHeader(context, userName, isDark),

          SizedBox(height: 10.h),

          // Two Main Stat Cards
          _buildMainStatsRow(context, state, isDark),

          SizedBox(height: 12.h),

          // Quick Actions
          _buildQuickActions(context, isDark),

          SizedBox(height: 12.h),

          // Recent Activities
          _buildSectionHeader(
            context,
            AppStrings.recentActivities,
            () => context.push(AppRoutes.activities),
            isDark,
          ),
          SizedBox(height: 6.h),

          if (state.recentActivities.isEmpty)
            _buildEmptyState(context, 'No recent activities', isDark)
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.recentActivities.length,
              addAutomaticKeepAlives: false,
              itemBuilder: (context, index) {
                final activity = state.recentActivities[index];
                return ActivityItem(
                  key: ValueKey(activity.id),
                  activity: activity,
                  isFirst: index == 0,
                  isLast: index == state.recentActivities.length - 1,
                  onTap: activity.leadId != null
                      ? () => context.push('/leads/${activity.leadId}')
                      : null,
                );
              },
            ),

          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, String name, bool isDark) {
    final firstName = name.split(' ').first;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppStrings.welcomeBack},',
              style: TextStyle(
                fontSize: 14.sp,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              firstName,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
        // Profile Avatar
        BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return GestureDetector(
                onTap: () => context.push(AppRoutes.profile),
                child: CircleAvatar(
                  radius: 20.r,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    state.user.initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }
            return AppEmpty.shrunk;
          },
        ),
      ],
    );
  }

  Widget _buildMainStatsRow(
      BuildContext context, DashboardLoaded state, bool isDark) {
    final totalFollowups = state.stats.pendingFollowups + state.stats.overdueFollowups;

    return Row(
      children: [
        Expanded(
          child: _LargeStatCard(
            title: 'Leads',
            value: state.stats.totalLeads.toString(),
            subtitle: '${state.stats.hotLeads} hot leads',
            icon: Icons.people_rounded,
            color: AppColors.primary,
            isDark: isDark,
            onTap: () => context.push(AppRoutes.leads),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _LargeStatCard(
            title: 'Follow-ups',
            value: totalFollowups.toString(),
            subtitle: state.stats.overdueFollowups > 0
                ? '${state.stats.overdueFollowups} overdue'
                : 'All on track',
            icon: Icons.schedule_rounded,
            color: state.stats.overdueFollowups > 0
                ? AppColors.warning
                : AppColors.success,
            isDark: isDark,
            onTap: () => context.push(AppRoutes.followups),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, AppStrings.quickActions, null, isDark),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                title: AppStrings.addLead,
                icon: Icons.person_add_outlined,
                color: AppColors.primary,
                onTap: () => context.push('${AppRoutes.leads}/create'),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: QuickActionButton(
                title: AppStrings.logActivity,
                icon: Icons.add_task_outlined,
                color: AppColors.secondary,
                onTap: () => context.push('${AppRoutes.activities}/log'),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: QuickActionButton(
                title: AppStrings.checkIn,
                icon: Icons.location_on_outlined,
                color: AppColors.success,
                onTap: () => context.push(AppRoutes.attendance),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: QuickActionButton(
                title: 'Follow-ups',
                icon: Icons.event_outlined,
                color: AppColors.warning,
                onTap: () => context.push(AppRoutes.followups),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    VoidCallback? onViewAll,
    bool isDark,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              AppStrings.viewAll,
              style: TextStyle(fontSize: 12.sp),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, bool isDark) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 36.sp,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            style: TextStyle(
              fontSize: 13.sp,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message, bool isDark) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: AppColors.error,
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              style: TextStyle(
                fontSize: 16.sp,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () {
                context.read<DashboardBloc>().add(const DashboardLoadRequested());
              },
              icon: const Icon(Icons.refresh),
              label: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardSkeleton(BuildContext context, String userName, bool isDark) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header (show actual header, not skeleton)
          _buildWelcomeHeader(context, userName, isDark),

          SizedBox(height: 10.h),

          // Skeleton Stats Cards
          Row(
            children: [
              const Expanded(child: StatsCardSkeleton()),
              SizedBox(width: 10.w),
              const Expanded(child: StatsCardSkeleton()),
            ],
          ),

          SizedBox(height: 12.h),

          // Quick Actions section header
          _buildSectionHeader(context, AppStrings.quickActions, null, isDark),
          SizedBox(height: 8.h),

          // Quick Action buttons (actual, not skeleton - they're static)
          Row(
            children: [
              Expanded(
                child: QuickActionButton(
                  title: AppStrings.addLead,
                  icon: Icons.person_add_outlined,
                  color: AppColors.primary,
                  onTap: () => context.push('${AppRoutes.leads}/create'),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: QuickActionButton(
                  title: AppStrings.logActivity,
                  icon: Icons.add_task_outlined,
                  color: AppColors.secondary,
                  onTap: () => context.push('${AppRoutes.activities}/log'),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: QuickActionButton(
                  title: AppStrings.checkIn,
                  icon: Icons.location_on_outlined,
                  color: AppColors.success,
                  onTap: () => context.push(AppRoutes.attendance),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: QuickActionButton(
                  title: 'Follow-ups',
                  icon: Icons.event_outlined,
                  color: AppColors.warning,
                  onTap: () => context.push(AppRoutes.followups),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Recent Activities section
          _buildSectionHeader(
            context,
            AppStrings.recentActivities,
            () => context.push(AppRoutes.activities),
            isDark,
          ),
          SizedBox(height: 6.h),

          // Skeleton Activity items
          const ActivityListSkeleton(itemCount: 3),

          SizedBox(height: 10.h),
        ],
      ),
    );
  }
}

/// Large stat card for main dashboard metrics
class _LargeStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isDark;
  final VoidCallback? onTap;

  const _LargeStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Light background with dark text for better visibility
    final bgColor = isDark ? AppColors.cardDark : Colors.white;
    final textColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final subtextColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isDark ? Colors.white12 : Colors.black.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20.sp,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: subtextColor,
                    size: 14.sp,
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
