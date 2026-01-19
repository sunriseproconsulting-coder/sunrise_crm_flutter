import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/di/feature_registry.dart';
import '../core/widgets/feature_loader.dart';
import '../core/widgets/page_transitions.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/dashboard/presentation/pages/main_shell.dart';
import '../features/leads/presentation/bloc/lead_bloc.dart';
import '../features/leads/presentation/bloc/lead_event.dart';
import '../features/leads/presentation/bloc/lead_state.dart';
import '../features/leads/presentation/pages/create_lead_page.dart';
import '../features/leads/presentation/pages/favorites_page.dart';
import '../features/leads/presentation/pages/lead_detail_page.dart';
import '../features/leads/presentation/pages/lead_list_page.dart';
import '../features/activities/presentation/bloc/activity_bloc.dart';
import '../features/activities/presentation/pages/activity_list_page.dart';
import '../features/activities/presentation/pages/lead_activity_page.dart';
import '../features/attendance/presentation/bloc/attendance_bloc.dart';
import '../features/attendance/presentation/pages/attendance_page.dart';
import '../features/followups/domain/entities/followup.dart';
import '../features/followups/presentation/bloc/followup_bloc.dart';
import '../features/followups/presentation/pages/followup_list_page.dart';
import '../features/followups/presentation/pages/create_followup_page.dart';
import '../features/followups/presentation/pages/lead_followups_page.dart';

// Queries imports
import '../features/queries/presentation/bloc/query_bloc.dart';
import '../features/queries/presentation/pages/query_list_page.dart';
import '../features/queries/presentation/pages/query_detail_page.dart';
import '../features/queries/presentation/pages/raise_query_page.dart';
import '../features/queries/presentation/pages/lead_queries_page.dart';

// Leaves imports
import '../features/leaves/presentation/bloc/leave_bloc.dart';
import '../features/leaves/presentation/pages/leave_list_page.dart';
import '../features/leaves/presentation/pages/apply_leave_page.dart';
import '../features/leaves/presentation/pages/leave_balance_page.dart';
import '../features/leaves/presentation/pages/team_leaves_page.dart';

// Users imports
import '../features/users/presentation/bloc/user_bloc.dart';
import '../features/users/presentation/pages/user_list_page.dart';
import '../features/users/presentation/pages/user_detail_page.dart';
import '../features/users/presentation/pages/create_user_page.dart';
import '../features/users/presentation/pages/edit_user_page.dart';
import '../features/users/presentation/pages/team_hierarchy_page.dart';
import '../features/users/presentation/pages/team_members_page.dart';

// Finance imports
import '../features/finance/presentation/bloc/finance_bloc.dart';
import '../features/finance/presentation/pages/finance_dashboard_page.dart';
import '../features/finance/presentation/pages/salary_configs_page.dart';
import '../features/finance/presentation/pages/salary_payments_page.dart';
import '../features/finance/presentation/pages/expenses_page.dart';
import '../features/finance/presentation/pages/expense_categories_page.dart';
import '../features/finance/presentation/pages/recurring_expenses_page.dart';
import '../features/finance/presentation/pages/create_salary_config_page.dart';
import '../features/finance/presentation/pages/create_expense_page.dart';
import '../features/finance/presentation/pages/process_payment_page.dart';
import '../features/finance/presentation/pages/create_recurring_expense_page.dart';

// Cold Calling imports
import '../features/cold_calling/presentation/bloc/cold_calling_bloc.dart';
import '../features/cold_calling/presentation/pages/cold_calling_dashboard_page.dart';
import '../features/cold_calling/presentation/pages/cold_calling_list_page.dart';
import '../features/cold_calling/presentation/pages/societies_page.dart';
import '../features/cold_calling/presentation/pages/create_cold_calling_page.dart';
import '../features/cold_calling/presentation/pages/bulk_assignment_page.dart';

// Reports imports
import '../features/reports/presentation/bloc/report_bloc.dart';
import '../features/reports/presentation/pages/reports_dashboard_page.dart';
import '../features/reports/presentation/pages/lead_report_page.dart';
import '../features/reports/presentation/pages/performance_report_page.dart';
import '../features/reports/presentation/pages/attendance_report_page.dart';
import '../features/reports/presentation/pages/team_performance_page.dart';
import '../features/reports/presentation/pages/export_report_page.dart';

// Notifications imports
import '../features/notifications/presentation/bloc/notification_bloc.dart';
import '../features/notifications/presentation/pages/notification_list_page.dart';
import '../features/notifications/presentation/pages/notification_settings_page.dart';

// Settings imports
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../features/settings/presentation/pages/profile_page.dart';
import '../features/settings/presentation/pages/edit_profile_page.dart';
import '../features/settings/presentation/pages/change_password_page.dart';
import '../features/settings/presentation/pages/app_settings_page.dart';

import '../injection_container.dart';
import '../services/notification_service.dart';
import '../services/in_app_notification_service.dart';

/// Global navigator key for notifications
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// App routes
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String leads = '/leads';
  static const String leadDetail = '/leads/:id';
  static const String createLead = '/leads/create';
  static const String editLead = '/leads/:id/edit';
  static const String favorites = '/leads/favorites';
  static const String activities = '/activities';
  static const String followups = '/followups';
  static const String attendance = '/attendance';
  static const String queries = '/queries';
  static const String leaves = '/leaves';
  static const String users = '/users';
  static const String finance = '/finance';
  static const String coldCalling = '/cold-calling';
  static const String reports = '/reports';
  static const String notifications = '/notifications';
  static const String settings = '/settings';
  static const String profile = '/profile';
}

/// App Router configuration
class AppRouter {
  final AuthBloc authBloc;

  AppRouter({required this.authBloc}) {
    // Set navigator key for notification services
    NotificationService.navigatorKey = rootNavigatorKey;
    InAppNotificationService.navigatorKey = rootNavigatorKey;
  }

  late final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authState = authBloc.state;
      final isOnLoginPage = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.forgotPassword;
      final isOnSplash = state.matchedLocation == AppRoutes.splash;

      if (authState is AuthInitial || authState is AuthLoading) {
        return isOnSplash ? null : AppRoutes.splash;
      }

      if (authState is AuthUnauthenticated || authState is AuthError) {
        return isOnLoginPage ? null : AppRoutes.login;
      }

      if (authState is AuthAuthenticated) {
        if (isOnLoginPage || isOnSplash) {
          return AppRoutes.dashboard;
        }
      }

      return null;
    },
    routes: [
      // Splash / Auth Check
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),

      // Login
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),

      // Forgot Password
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // Lead routes (outside shell) - Use BlocProvider.value to reuse singleton
      GoRoute(
        path: '/leads/create',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.leads,
            builder: () => BlocProvider.value(
              value: sl<LeadBloc>(),
              child: const CreateLeadPage(),
            ),
          ),
        ),
      ),

      GoRoute(
        path: '/leads/favorites',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.leads,
            builder: () => BlocProvider.value(
              value: sl<LeadBloc>(),
              child: const FavoritesPage(),
            ),
          ),
        ),
      ),

      GoRoute(
        path: '/leads/:id',
        pageBuilder: (context, state) {
          final leadId = int.parse(state.pathParameters['id']!);
          return SmoothSlideTransitionPage(
            key: state.pageKey,
            child: FeatureLoader(
              feature: AppFeature.leads,
              builder: () => BlocProvider.value(
                value: sl<LeadBloc>(),
                child: LeadDetailPage(leadId: leadId),
              ),
            ),
          );
        },
      ),

      GoRoute(
        path: '/leads/:id/edit',
        pageBuilder: (context, state) {
          final leadId = int.parse(state.pathParameters['id']!);
          return SmoothSlideTransitionPage(
            key: state.pageKey,
            child: FeatureLoader(
              feature: AppFeature.leads,
              builder: () {
                // Trigger the load event
                sl<LeadBloc>().add(GetLeadDetail(leadId));
                return BlocProvider.value(
                  value: sl<LeadBloc>(),
                  child: BlocBuilder<LeadBloc, LeadState>(
                    builder: (context, leadState) {
                      if (leadState is LeadDetailLoaded) {
                        return CreateLeadPage(editLead: leadState.lead);
                      }
                      return const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),

      GoRoute(
        path: '/leads/:id/activity',
        pageBuilder: (context, state) {
          final leadId = int.parse(state.pathParameters['id']!);
          final leadName = state.uri.queryParameters['name'] ?? 'Lead';
          return SmoothSlideTransitionPage(
            key: state.pageKey,
            child: FeatureLoader(
              feature: AppFeature.activities,
              builder: () => BlocProvider.value(
                value: sl<ActivityBloc>(),
                child: LeadActivityPage(leadId: leadId, leadName: leadName),
              ),
            ),
          );
        },
      ),

      GoRoute(
        path: '/leads/:id/followups',
        pageBuilder: (context, state) {
          final leadId = int.parse(state.pathParameters['id']!);
          return SmoothSlideTransitionPage(
            key: state.pageKey,
            child: FeatureLoader(
              feature: AppFeature.followups,
              builder: () => BlocProvider.value(
                value: sl<FollowupBloc>(),
                child: LeadFollowupsPage(leadId: leadId),
              ),
            ),
          );
        },
      ),

      GoRoute(
        path: '/leads/:id/queries',
        builder: (context, state) {
          final leadId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.queries,
            builder: () => BlocProvider(
              create: (_) => sl<QueryBloc>(),
              child: LeadQueriesPage(leadId: leadId),
            ),
          );
        },
      ),

      // Followup routes (outside shell) - Use BlocProvider.value to reuse singleton
      GoRoute(
        path: '/followups/create',
        pageBuilder: (context, state) {
          final leadId = state.uri.queryParameters['leadId'] != null
              ? int.tryParse(state.uri.queryParameters['leadId']!)
              : null;
          final leadName = state.uri.queryParameters['leadName'];
          return SmoothSlideTransitionPage(
            key: state.pageKey,
            child: FeatureLoader(
              feature: AppFeature.followups,
              builder: () => BlocProvider.value(
                value: sl<FollowupBloc>(),
                child: CreateFollowupPage(leadId: leadId, leadName: leadName),
              ),
            ),
          );
        },
      ),

      GoRoute(
        path: '/followups/edit/:id',
        builder: (context, state) {
          final followup = state.extra as Followup?;
          return FeatureLoader(
            feature: AppFeature.followups,
            builder: () => BlocProvider.value(
              value: sl<FollowupBloc>(),
              child: CreateFollowupPage(existingFollowup: followup),
            ),
          );
        },
      ),

      // Query routes (outside shell)
      GoRoute(
        path: '/queries/:id',
        builder: (context, state) {
          final queryId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.queries,
            builder: () => BlocProvider(
              create: (_) => sl<QueryBloc>(),
              child: QueryDetailPage(queryId: queryId),
            ),
          );
        },
      ),

      GoRoute(
        path: '/queries/raise',
        builder: (context, state) {
          final leadIdStr = state.uri.queryParameters['leadId'];
          if (leadIdStr == null) {
            return const Scaffold(
              body: Center(child: Text('Lead ID is required')),
            );
          }
          final leadId = int.parse(leadIdStr);
          return FeatureLoader(
            feature: AppFeature.queries,
            builder: () => BlocProvider(
              create: (_) => sl<QueryBloc>(),
              child: RaiseQueryPage(leadId: leadId),
            ),
          );
        },
      ),

      // Leave routes (outside shell)
      GoRoute(
        path: '/leaves/apply',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.leaves,
          builder: () => BlocProvider(
            create: (_) => sl<LeaveBloc>(),
            child: const ApplyLeavePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/leaves/balance',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.leaves,
          builder: () => BlocProvider(
            create: (_) => sl<LeaveBloc>(),
            child: const LeaveBalancePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/leaves/team',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.leaves,
          builder: () => BlocProvider(
            create: (_) => sl<LeaveBloc>(),
            child: const TeamLeavesPage(),
          ),
        ),
      ),

      // User routes (outside shell)
      GoRoute(
        path: '/users/create',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.users,
          builder: () => BlocProvider(
            create: (_) => sl<UserBloc>(),
            child: const CreateUserPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/users/:id',
        builder: (context, state) {
          final userId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.users,
            builder: () => BlocProvider(
              create: (_) => sl<UserBloc>(),
              child: UserDetailPage(userId: userId),
            ),
          );
        },
      ),

      GoRoute(
        path: '/users/:id/edit',
        builder: (context, state) {
          final userId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.users,
            builder: () => BlocProvider(
              create: (_) => sl<UserBloc>(),
              child: EditUserPage(userId: userId),
            ),
          );
        },
      ),

      GoRoute(
        path: '/users/team/:id',
        builder: (context, state) {
          final teamLeadId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.users,
            builder: () => BlocProvider(
              create: (_) => sl<UserBloc>(),
              child: TeamMembersPage(teamLeadId: teamLeadId),
            ),
          );
        },
      ),

      GoRoute(
        path: '/users/hierarchy',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.users,
          builder: () => BlocProvider(
            create: (_) => sl<UserBloc>(),
            child: const TeamHierarchyPage(),
          ),
        ),
      ),

      // Finance routes (outside shell)
      GoRoute(
        path: '/finance/salary-configs',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const SalaryConfigsPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/salary-configs/create',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const CreateSalaryConfigPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/salary-payments',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const SalaryPaymentsPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/salary-payments/:id/process',
        builder: (context, state) {
          final paymentId = int.parse(state.pathParameters['id']!);
          return FeatureLoader(
            feature: AppFeature.finance,
            builder: () => BlocProvider(
              create: (_) => sl<FinanceBloc>(),
              child: ProcessPaymentPage(paymentId: paymentId),
            ),
          );
        },
      ),

      GoRoute(
        path: '/finance/expenses',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const ExpensesPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/expenses/create',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const CreateExpensePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/expense-categories',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const ExpenseCategoriesPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/recurring-expenses',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const RecurringExpensesPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/finance/recurring-expenses/create',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.finance,
          builder: () => BlocProvider(
            create: (_) => sl<FinanceBloc>(),
            child: const CreateRecurringExpensePage(),
          ),
        ),
      ),

      // Cold Calling routes (outside shell)
      GoRoute(
        path: '/cold-calling/list',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.coldCalling,
          builder: () => BlocProvider(
            create: (_) => sl<ColdCallingBloc>(),
            child: const ColdCallingListPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/cold-calling/create',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.coldCalling,
          builder: () => BlocProvider(
            create: (_) => sl<ColdCallingBloc>(),
            child: const CreateColdCallingPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/cold-calling/societies',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.coldCalling,
          builder: () => BlocProvider(
            create: (_) => sl<ColdCallingBloc>(),
            child: const SocietiesPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/cold-calling/bulk-assign',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.coldCalling,
          builder: () => BlocProvider(
            create: (_) => sl<ColdCallingBloc>(),
            child: const BulkAssignmentPage(),
          ),
        ),
      ),

      // Reports routes (outside shell)
      GoRoute(
        path: '/reports/leads',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.reports,
          builder: () => BlocProvider(
            create: (_) => sl<ReportBloc>(),
            child: const LeadReportPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/reports/performance',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.reports,
          builder: () => BlocProvider(
            create: (_) => sl<ReportBloc>(),
            child: const PerformanceReportPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/reports/attendance',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.reports,
          builder: () => BlocProvider(
            create: (_) => sl<ReportBloc>(),
            child: const AttendanceReportPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/reports/team-performance',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.reports,
          builder: () => BlocProvider(
            create: (_) => sl<ReportBloc>(),
            child: const TeamPerformancePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/reports/export',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.reports,
          builder: () => BlocProvider(
            create: (_) => sl<ReportBloc>(),
            child: const ExportReportPage(),
          ),
        ),
      ),

      // Profile route (direct path)
      GoRoute(
        path: '/profile',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.settings,
            builder: () => BlocProvider(
              create: (_) => sl<SettingsBloc>(),
              child: const ProfilePage(),
            ),
          ),
        ),
      ),

      // Profile edit route
      GoRoute(
        path: '/profile/edit',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.settings,
            builder: () => BlocProvider(
              create: (_) => sl<SettingsBloc>(),
              child: const EditProfilePage(),
            ),
          ),
        ),
      ),

      // Profile change password route
      GoRoute(
        path: '/profile/change-password',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.settings,
            builder: () => BlocProvider(
              create: (_) => sl<SettingsBloc>(),
              child: const ChangePasswordPage(),
            ),
          ),
        ),
      ),

      // Settings routes (outside shell)
      GoRoute(
        path: '/settings/profile',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.settings,
          builder: () => BlocProvider(
            create: (_) => sl<SettingsBloc>(),
            child: const ProfilePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/settings/profile/edit',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.settings,
          builder: () => BlocProvider(
            create: (_) => sl<SettingsBloc>(),
            child: const EditProfilePage(),
          ),
        ),
      ),

      GoRoute(
        path: '/settings/change-password',
        builder: (context, state) => FeatureLoader(
          feature: AppFeature.settings,
          builder: () => BlocProvider(
            create: (_) => sl<SettingsBloc>(),
            child: const ChangePasswordPage(),
          ),
        ),
      ),

      GoRoute(
        path: '/settings/app',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.settings,
            builder: () => BlocProvider(
              create: (_) => sl<SettingsBloc>(),
              child: const AppSettingsPage(),
            ),
          ),
        ),
      ),

      // Notification settings route
      GoRoute(
        path: '/notifications/settings',
        pageBuilder: (context, state) => SmoothSlideTransitionPage(
          key: state.pageKey,
          child: FeatureLoader(
            feature: AppFeature.notifications,
            builder: () => BlocProvider(
              create: (_) => sl<NotificationBloc>(),
              child: const NotificationSettingsPage(),
            ),
          ),
        ),
      ),

      // Main Shell with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.dashboard,
                builder: () => const DashboardPage(),
              ),
            ),
          ),

          // Leads - Use BlocProvider.value to reuse singleton and preserve state
          GoRoute(
            path: AppRoutes.leads,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.leads,
                builder: () => BlocProvider.value(
                  value: sl<LeadBloc>(),
                  child: const LeadListPage(),
                ),
              ),
            ),
          ),

          // Activities - Use BlocProvider.value to reuse singleton and preserve state
          GoRoute(
            path: AppRoutes.activities,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.activities,
                builder: () => BlocProvider.value(
                  value: sl<ActivityBloc>(),
                  child: const ActivityListPage(),
                ),
              ),
            ),
          ),

          // Attendance
          GoRoute(
            path: AppRoutes.attendance,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.attendance,
                builder: () => BlocProvider(
                  create: (_) => sl<AttendanceBloc>(),
                  child: const AttendancePage(),
                ),
              ),
            ),
          ),

          // Follow-ups - Use BlocProvider.value to reuse singleton and preserve state
          GoRoute(
            path: AppRoutes.followups,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.followups,
                builder: () => BlocProvider.value(
                  value: sl<FollowupBloc>(),
                  child: const FollowupListPage(),
                ),
              ),
            ),
          ),

          // Queries
          GoRoute(
            path: AppRoutes.queries,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.queries,
                builder: () => BlocProvider(
                  create: (_) => sl<QueryBloc>(),
                  child: const QueryListPage(),
                ),
              ),
            ),
          ),

          // Leaves
          GoRoute(
            path: AppRoutes.leaves,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.leaves,
                builder: () => BlocProvider(
                  create: (_) => sl<LeaveBloc>(),
                  child: const LeaveListPage(),
                ),
              ),
            ),
          ),

          // Users
          GoRoute(
            path: AppRoutes.users,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.users,
                builder: () => BlocProvider(
                  create: (_) => sl<UserBloc>(),
                  child: const UserListPage(),
                ),
              ),
            ),
          ),

          // Finance
          GoRoute(
            path: AppRoutes.finance,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.finance,
                builder: () => BlocProvider(
                  create: (_) => sl<FinanceBloc>(),
                  child: const FinanceDashboardPage(),
                ),
              ),
            ),
          ),

          // Cold Calling
          GoRoute(
            path: AppRoutes.coldCalling,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.coldCalling,
                builder: () => BlocProvider(
                  create: (_) => sl<ColdCallingBloc>(),
                  child: const ColdCallingDashboardPage(),
                ),
              ),
            ),
          ),

          // Reports
          GoRoute(
            path: AppRoutes.reports,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.reports,
                builder: () => BlocProvider(
                  create: (_) => sl<ReportBloc>(),
                  child: const ReportsDashboardPage(),
                ),
              ),
            ),
          ),

          // Notifications
          GoRoute(
            path: AppRoutes.notifications,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.notifications,
                builder: () => BlocProvider(
                  create: (_) => sl<NotificationBloc>(),
                  child: const NotificationListPage(),
                ),
              ),
            ),
          ),

          // Settings
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: FeatureLoader(
                feature: AppFeature.settings,
                builder: () => BlocProvider(
                  create: (_) => sl<SettingsBloc>(),
                  child: const ProfilePage(),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
}

/// Splash page shown while checking auth status
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.apartment_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Sunrise Pro CRM',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

/// Stream for GoRouter refresh
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) => notifyListeners());
  }
}
