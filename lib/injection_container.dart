import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:local_auth/local_auth.dart';

import 'core/di/feature_registry.dart';
import 'core/network/api_client.dart';
import 'core/network/auth_interceptor.dart';
import 'core/network/network_info.dart';
import 'services/secure_storage_service.dart';
import 'services/notification_service.dart';
import 'services/sync_service.dart';
import 'services/biometric_service.dart';
import 'services/lead_cache_service.dart';
import 'services/hive_cache_manager.dart';
import 'services/delta_sync_service.dart';

// Features - Auth (Always loaded at startup)
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/get_startup_data.dart';
import 'features/auth/domain/usecases/login_user.dart';
import 'features/auth/domain/usecases/logout_user.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Features - Dashboard
import 'features/dashboard/data/datasources/dashboard_remote_datasource.dart';
import 'features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'features/dashboard/domain/repositories/dashboard_repository.dart';
import 'features/dashboard/domain/usecases/get_dashboard_stats.dart';
import 'features/dashboard/domain/usecases/get_recent_activities.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';

// Features - Leads
import 'features/leads/data/datasources/lead_remote_datasource.dart';
import 'features/leads/data/repositories/lead_repository_impl.dart';
import 'features/leads/domain/repositories/lead_repository.dart';
import 'features/leads/domain/usecases/get_leads.dart';
import 'features/leads/domain/usecases/lead_usecases.dart';
import 'features/leads/presentation/bloc/lead_bloc.dart';

// Features - Activities
import 'features/activities/data/datasources/activity_remote_datasource.dart';
import 'features/activities/data/repositories/activity_repository_impl.dart';
import 'features/activities/domain/repositories/activity_repository.dart';
import 'features/activities/domain/usecases/activity_usecases.dart';
import 'features/activities/presentation/bloc/activity_bloc.dart';

// Features - Attendance
import 'features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'features/attendance/data/repositories/attendance_repository_impl.dart';
import 'features/attendance/domain/repositories/attendance_repository.dart';
import 'features/attendance/domain/usecases/attendance_usecases.dart';
import 'features/attendance/presentation/bloc/attendance_bloc.dart';

// Features - Followups
import 'features/followups/data/datasources/followup_remote_datasource.dart';
import 'features/followups/data/repositories/followup_repository_impl.dart';
import 'features/followups/domain/repositories/followup_repository.dart';
import 'features/followups/domain/usecases/followup_usecases.dart';
import 'features/followups/presentation/bloc/followup_bloc.dart';

// Features - Queries
import 'features/queries/data/datasources/query_remote_datasource.dart';
import 'features/queries/data/repositories/query_repository_impl.dart';
import 'features/queries/domain/repositories/query_repository.dart';
import 'features/queries/domain/usecases/query_usecases.dart';
import 'features/queries/presentation/bloc/query_bloc.dart';

// Features - Leaves
import 'features/leaves/data/datasources/leave_remote_datasource.dart';
import 'features/leaves/data/repositories/leave_repository_impl.dart';
import 'features/leaves/domain/repositories/leave_repository.dart';
import 'features/leaves/domain/usecases/leave_usecases.dart';
import 'features/leaves/presentation/bloc/leave_bloc.dart';

// Features - Users
import 'features/users/data/datasources/user_remote_datasource.dart';
import 'features/users/data/repositories/user_repository_impl.dart';
import 'features/users/domain/repositories/user_repository.dart';
import 'features/users/domain/usecases/user_usecases.dart';
import 'features/users/presentation/bloc/user_bloc.dart';

// Features - Finance
import 'features/finance/data/datasources/finance_remote_datasource.dart';
import 'features/finance/data/repositories/finance_repository_impl.dart';
import 'features/finance/domain/repositories/finance_repository.dart';
import 'features/finance/domain/usecases/finance_usecases.dart';
import 'features/finance/presentation/bloc/finance_bloc.dart';

// Features - Cold Calling
import 'features/cold_calling/data/datasources/cold_calling_remote_datasource.dart';
import 'features/cold_calling/data/repositories/cold_calling_repository_impl.dart';
import 'features/cold_calling/domain/repositories/cold_calling_repository.dart';
import 'features/cold_calling/domain/usecases/cold_calling_usecases.dart';
import 'features/cold_calling/presentation/bloc/cold_calling_bloc.dart';

// Features - Reports
import 'features/reports/data/datasources/report_remote_datasource.dart';
import 'features/reports/data/repositories/report_repository_impl.dart';
import 'features/reports/domain/repositories/report_repository.dart';
import 'features/reports/domain/usecases/report_usecases.dart';
import 'features/reports/presentation/bloc/report_bloc.dart';

// Features - Notifications
import 'features/notifications/data/datasources/notification_remote_datasource.dart';
import 'features/notifications/data/repositories/notification_repository_impl.dart';
import 'features/notifications/domain/repositories/notification_repository.dart';
import 'features/notifications/domain/usecases/notification_usecases.dart';
import 'features/notifications/presentation/bloc/notification_bloc.dart';

// Features - Settings
import 'features/settings/data/datasources/settings_remote_datasource.dart';
import 'features/settings/data/datasources/settings_local_datasource.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/domain/usecases/settings_usecases.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';

/// Global service locator instance
final sl = GetIt.instance;

/// Feature registry for lazy loading
final featureRegistry = FeatureRegistry();

/// Initialize only core dependencies (FAST - called at app startup)
/// This should complete in < 500ms
Future<void> initCoreDependencies() async {
  // Reset feature registry to ensure it's in sync with GetIt
  featureRegistry.reset();

  if (kDebugMode) {
    print('⚡ Starting core initialization...');
    final stopwatch = Stopwatch()..start();
  }

  //! External dependencies - Run in parallel where possible
  final sharedPreferencesFuture = SharedPreferences.getInstance();

  // Register synchronous dependencies first
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => LocalAuthentication());
  sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());

  // Initialize secure storage to pre-load tokens into memory cache
  // This prevents race conditions where API calls are made before token is loaded
  await sl<SecureStorageService>().initialize();

  // Wait for SharedPreferences
  final sharedPreferences = await sharedPreferencesFuture;
  sl.registerLazySingleton(() => sharedPreferences);

  //! Core services
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl()),
  );

  sl.registerLazySingleton<SyncService>(
    () => SyncService(networkInfo: sl()),
  );

  sl.registerLazySingleton<AuthInterceptor>(
    () => AuthInterceptor(
      tokenStorage: sl<SecureStorageService>(),
      onAuthenticationFailed: () {
        if (sl.isRegistered<AuthBloc>()) {
          sl<AuthBloc>().add(const AuthLogoutRequested());
        }
      },
    ),
  );

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(authInterceptor: sl()),
  );

  // Biometric Service
  sl.registerLazySingleton(() => BiometricService());

  // Lead Cache Service
  sl.registerLazySingleton(() => LeadCacheService(sl()));

  // Hive Cache Manager (Offline-First)
  sl.registerLazySingleton<HiveCacheManager>(() => HiveCacheManager());

  // Delta Sync Service
  sl.registerLazySingleton<DeltaSyncService>(
    () => DeltaSyncService(
      apiClient: sl(),
      networkInfo: sl(),
      cacheManager: sl(),
    ),
  );

  //! Auth Feature - Always needed at startup
  await _initAuthFeature();

  //! Initialize all features (fast because they use registerLazySingleton)
  //! These just register factories - actual objects created on first use
  await Future.wait([
    _initDashboardFeature(),
    _initLeadsFeature(),
    _initActivitiesFeature(),
    _initFollowupsFeature(),
    _initNotificationsFeature(),
  ]);

  if (kDebugMode) print('✅ Core features initialized');

  // Initialize secondary features (drawer items) - non-blocking
  Future.wait([
    _initAttendanceFeature(),
    _initQueriesFeature(),
    _initLeavesFeature(),
    _initUsersFeature(),
    _initFinanceFeature(),
    _initColdCallingFeature(),
    _initReportsFeature(),
    _initSettingsFeature(),
  ]).then((_) {
    if (kDebugMode) print('✅ All features initialized');
  });
}

/// Initialize Auth feature (required at startup)
Future<void> _initAuthFeature() async {
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      secureStorage: sl(),
      sharedPreferences: sl(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => LoginUser(sl()));
  sl.registerLazySingleton(() => LogoutUser(sl()));
  sl.registerLazySingleton(() => GetCurrentUser(sl()));
  sl.registerLazySingleton(() => GetStartupData(sl()));

  sl.registerLazySingleton(
    () => AuthBloc(
      loginUser: sl(),
      logoutUser: sl(),
      getCurrentUser: sl(),
      getStartupData: sl(),
      biometricService: sl(),
    ),
  );
}

/// Initialize background services (can be called after app is visible)
Future<void> initBackgroundServices() async {
  // Initialize sync service
  final syncService = sl<SyncService>();
  await syncService.initialize();

  // Initialize Hive cache manager (Offline-First)
  try {
    final cacheManager = sl<HiveCacheManager>();
    await cacheManager.initialize();
    if (kDebugMode) {
      print('HiveCacheManager initialized successfully');
    }

    // Initialize delta sync service
    final deltaSyncService = sl<DeltaSyncService>();
    await deltaSyncService.initialize();
    if (kDebugMode) {
      print('DeltaSyncService initialized successfully');
    }
  } catch (e) {
    if (kDebugMode) {
      print('Offline-first services initialization failed: $e');
    }
  }

  // Initialize notifications in background
  try {
    await ensureFeatureInitialized(AppFeature.notifications);
    final notificationService = NotificationService(remoteDataSource: sl());
    if (!sl.isRegistered<NotificationService>()) {
      sl.registerLazySingleton<NotificationService>(() => notificationService);
    }
    await notificationService.initialize();

    // Set external user ID if user is already logged in
    // This handles the case where login happened before NotificationService was ready
    try {
      final authLocalDataSource = sl<AuthLocalDataSource>();
      final cachedUser = await authLocalDataSource.getCachedUser();
      if (cachedUser != null) {
        await notificationService.setExternalUserId(cachedUser.id.toString());
        if (kDebugMode) {
          print('OneSignal external user ID set for user: ${cachedUser.id}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to set OneSignal external user ID: $e');
      }
    }
  } catch (e) {
    if (kDebugMode) {
      print('Notification service initialization failed: $e');
    }
  }
}

/// Ensure a feature is initialized before use
Future<void> ensureFeatureInitialized(AppFeature feature) async {
  // Always try to initialize - the init functions check if already registered
  try {
    await _initFeature(feature);
    featureRegistry.markInitialized(feature);
  } catch (e) {
    if (kDebugMode) {
      print('❌ Error initializing feature ${feature.name}: $e');
    }
    rethrow;
  }
}

/// Initialize a specific feature
Future<void> _initFeature(AppFeature feature) async {
  if (kDebugMode) {
    print('📦 Initializing feature: ${feature.name}');
  }

  try {
    switch (feature) {
      case AppFeature.dashboard:
        await _initDashboardFeature();
        break;
      case AppFeature.leads:
        await _initLeadsFeature();
        break;
      case AppFeature.activities:
        await _initActivitiesFeature();
        break;
      case AppFeature.attendance:
        await _initAttendanceFeature();
        break;
      case AppFeature.followups:
        await _initFollowupsFeature();
        break;
      case AppFeature.queries:
        await _initQueriesFeature();
        break;
      case AppFeature.leaves:
        await _initLeavesFeature();
        break;
      case AppFeature.users:
        await _initUsersFeature();
        break;
      case AppFeature.finance:
        await _initFinanceFeature();
        break;
      case AppFeature.coldCalling:
        await _initColdCallingFeature();
        break;
      case AppFeature.reports:
        await _initReportsFeature();
        break;
      case AppFeature.notifications:
        await _initNotificationsFeature();
        break;
      case AppFeature.settings:
        await _initSettingsFeature();
        break;
    }

    if (kDebugMode) {
      print('✅ Feature initialized: ${feature.name}');
    }
  } catch (e, stackTrace) {
    if (kDebugMode) {
      print('❌ Failed to initialize feature ${feature.name}: $e');
      print('Stack trace: $stackTrace');
    }
    rethrow;
  }
}

/// Initialize Dashboard feature
Future<void> _initDashboardFeature() async {
  if (sl.isRegistered<DashboardBloc>()) return;

  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetDashboardStats(sl()));
  sl.registerLazySingleton(() => GetRecentActivities(sl()));

  // Singleton to preserve state across navigation
  sl.registerLazySingleton(
    () => DashboardBloc(
      getDashboardStats: sl(),
      getRecentActivities: sl(),
    ),
  );
}

/// Initialize Leads feature
Future<void> _initLeadsFeature() async {
  if (sl.isRegistered<LeadBloc>()) return;

  sl.registerLazySingleton<LeadRemoteDataSource>(
    () => LeadRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<LeadRepository>(
    () => LeadRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
      syncService: sl(),
      cacheManager: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetLeads(sl()));
  sl.registerLazySingleton(() => GetLeadById(sl()));
  sl.registerLazySingleton(() => CreateLead(sl()));
  sl.registerLazySingleton(() => UpdateLead(sl()));
  sl.registerLazySingleton(() => DeleteLead(sl()));
  sl.registerLazySingleton(() => ToggleLeadFavorite(sl()));
  sl.registerLazySingleton(() => UpdateLeadStatus(sl()));
  sl.registerLazySingleton(() => AssignLead(sl()));
  sl.registerLazySingleton(() => SearchLeads(sl()));
  sl.registerLazySingleton(() => GetFavoriteLeads(sl()));

  // Singleton to preserve state across navigation
  sl.registerLazySingleton(
    () => LeadBloc(
      getLeads: sl(),
      getLeadById: sl(),
      createLead: sl(),
      updateLead: sl(),
      deleteLead: sl(),
      toggleFavorite: sl(),
      updateStatus: sl(),
      assignLead: sl(),
      searchLeadsUseCase: sl(),
      getFavorites: sl(),
    ),
  );
}

/// Initialize Activities feature
Future<void> _initActivitiesFeature() async {
  // Each component checks if registered before registering

  // Register data source if not already registered
  if (!sl.isRegistered<ActivityRemoteDataSource>()) {
    sl.registerLazySingleton<ActivityRemoteDataSource>(
      () => ActivityRemoteDataSourceImpl(apiClient: sl()),
    );
  }

  // Register repository if not already registered
  if (!sl.isRegistered<ActivityRepository>()) {
    sl.registerLazySingleton<ActivityRepository>(
      () => ActivityRepositoryImpl(
        remoteDataSource: sl(),
        networkInfo: sl(),
      ),
    );
  }

  // Register use cases if not already registered
  if (!sl.isRegistered<GetActivities>()) {
    sl.registerLazySingleton(() => GetActivities(sl()));
  }
  if (!sl.isRegistered<GetLeadActivities>()) {
    sl.registerLazySingleton(() => GetLeadActivities(sl()));
  }
  if (!sl.isRegistered<GetTodayActivities>()) {
    sl.registerLazySingleton(() => GetTodayActivities(sl()));
  }
  if (!sl.isRegistered<LogCall>()) {
    sl.registerLazySingleton(() => LogCall(sl()));
  }
  if (!sl.isRegistered<LogWhatsApp>()) {
    sl.registerLazySingleton(() => LogWhatsApp(sl()));
  }
  if (!sl.isRegistered<LogSms>()) {
    sl.registerLazySingleton(() => LogSms(sl()));
  }
  if (!sl.isRegistered<LogEmail>()) {
    sl.registerLazySingleton(() => LogEmail(sl()));
  }
  if (!sl.isRegistered<LogSiteVisit>()) {
    sl.registerLazySingleton(() => LogSiteVisit(sl()));
  }
  if (!sl.isRegistered<LogMeeting>()) {
    sl.registerLazySingleton(() => LogMeeting(sl()));
  }
  if (!sl.isRegistered<LogNote>()) {
    sl.registerLazySingleton(() => LogNote(sl()));
  }
  if (!sl.isRegistered<DeleteActivity>()) {
    sl.registerLazySingleton(() => DeleteActivity(sl()));
  }

  // Register ActivityBloc if not already registered (Singleton to preserve state)
  if (!sl.isRegistered<ActivityBloc>()) {
    sl.registerLazySingleton(
      () => ActivityBloc(
        getActivities: sl(),
        getLeadActivities: sl(),
        getTodayActivities: sl(),
        logCall: sl(),
        logWhatsApp: sl(),
        logSms: sl(),
        logEmail: sl(),
        logSiteVisit: sl(),
        logMeeting: sl(),
        logNote: sl(),
        deleteActivity: sl(),
      ),
    );
  }
}

/// Initialize Attendance feature
Future<void> _initAttendanceFeature() async {
  if (sl.isRegistered<AttendanceBloc>()) return;

  sl.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetTodayAttendance(sl()));
  sl.registerLazySingleton(() => CheckIn(sl()));
  sl.registerLazySingleton(() => CheckOut(sl()));
  sl.registerLazySingleton(() => GetAttendanceHistory(sl()));
  sl.registerLazySingleton(() => GetAttendanceSummary(sl()));
  sl.registerLazySingleton(() => GetTeamAttendance(sl()));
  sl.registerLazySingleton(() => MarkAttendance(sl()));

  sl.registerFactory(
    () => AttendanceBloc(
      getTodayAttendance: sl(),
      checkIn: sl(),
      checkOut: sl(),
      getAttendanceHistory: sl(),
      getAttendanceSummary: sl(),
      getTeamAttendance: sl(),
      markAttendance: sl(),
    ),
  );
}

/// Initialize Followups feature
Future<void> _initFollowupsFeature() async {
  if (sl.isRegistered<FollowupBloc>()) return;

  sl.registerLazySingleton<FollowupRemoteDataSource>(
    () => FollowupRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<FollowupRepository>(
    () => FollowupRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetFollowups(sl()));
  sl.registerLazySingleton(() => GetFollowupById(sl()));
  sl.registerLazySingleton(() => GetTodayFollowups(sl()));
  sl.registerLazySingleton(() => GetOverdueFollowups(sl()));
  sl.registerLazySingleton(() => GetUpcomingFollowups(sl()));
  sl.registerLazySingleton(() => GetLeadFollowups(sl()));
  sl.registerLazySingleton(() => GetFollowupCounts(sl()));
  sl.registerLazySingleton(() => CreateFollowup(sl()));
  sl.registerLazySingleton(() => UpdateFollowup(sl()));
  sl.registerLazySingleton(() => CompleteFollowup(sl()));
  sl.registerLazySingleton(() => CancelFollowup(sl()));
  sl.registerLazySingleton(() => SnoozeFollowup(sl()));
  sl.registerLazySingleton(() => DeleteFollowup(sl()));

  // Singleton to preserve state across navigation
  sl.registerLazySingleton(
    () => FollowupBloc(
      getFollowups: sl(),
      getTodayFollowups: sl(),
      getOverdueFollowups: sl(),
      getUpcomingFollowups: sl(),
      getLeadFollowups: sl(),
      getFollowupCounts: sl(),
      createFollowup: sl(),
      updateFollowup: sl(),
      completeFollowup: sl(),
      cancelFollowup: sl(),
      snoozeFollowup: sl(),
      deleteFollowup: sl(),
    ),
  );
}

/// Initialize Queries feature
Future<void> _initQueriesFeature() async {
  if (sl.isRegistered<QueryBloc>()) return;

  sl.registerLazySingleton<QueryRemoteDataSource>(
    () => QueryRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<QueryRepository>(
    () => QueryRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetQueries(sl()));
  sl.registerLazySingleton(() => GetQueriesByLead(sl()));
  sl.registerLazySingleton(() => GetQueryById(sl()));
  sl.registerLazySingleton(() => RaiseQuery(sl()));
  sl.registerLazySingleton(() => ReplyToQuery(sl()));
  sl.registerLazySingleton(() => CloseQuery(sl()));
  sl.registerLazySingleton(() => AssignQuery(sl()));
  sl.registerLazySingleton(() => UpdateQueryStatus(sl()));

  sl.registerFactory(
    () => QueryBloc(
      getQueries: sl(),
      getQueriesByLead: sl(),
      getQueryById: sl(),
      raiseQuery: sl(),
      replyToQuery: sl(),
      closeQuery: sl(),
      assignQuery: sl(),
      updateQueryStatus: sl(),
    ),
  );
}

/// Initialize Leaves feature
Future<void> _initLeavesFeature() async {
  if (sl.isRegistered<LeaveBloc>()) return;

  sl.registerLazySingleton<LeaveRemoteDataSource>(
    () => LeaveRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<LeaveRepository>(
    () => LeaveRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetLeaves(sl()));
  sl.registerLazySingleton(() => GetTeamLeaves(sl()));
  sl.registerLazySingleton(() => GetLeaveById(sl()));
  sl.registerLazySingleton(() => ApplyLeave(sl()));
  sl.registerLazySingleton(() => ApproveLeave(sl()));
  sl.registerLazySingleton(() => RejectLeave(sl()));
  sl.registerLazySingleton(() => CancelLeave(sl()));
  sl.registerLazySingleton(() => GetLeaveBalance(sl()));
  sl.registerLazySingleton(() => GetLeaveTypes(sl()));

  sl.registerFactory(
    () => LeaveBloc(
      getLeaves: sl(),
      getTeamLeaves: sl(),
      getLeaveById: sl(),
      applyLeave: sl(),
      approveLeave: sl(),
      rejectLeave: sl(),
      cancelLeave: sl(),
      getLeaveBalance: sl(),
      getLeaveTypes: sl(),
    ),
  );
}

/// Initialize Users feature
Future<void> _initUsersFeature() async {
  if (sl.isRegistered<UserBloc>()) return;

  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
  );

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetUsers(sl()));
  sl.registerLazySingleton(() => GetUserById(sl()));
  sl.registerLazySingleton(() => CreateUser(sl()));
  sl.registerLazySingleton(() => UpdateUser(sl()));
  sl.registerLazySingleton(() => DeleteUser(sl()));
  sl.registerLazySingleton(() => ActivateUser(sl()));
  sl.registerLazySingleton(() => DeactivateUser(sl()));
  sl.registerLazySingleton(() => ResetUserPassword(sl()));
  sl.registerLazySingleton(() => GetTeamMembers(sl()));
  sl.registerLazySingleton(() => GetTeamHierarchy(sl()));
  sl.registerLazySingleton(() => GetRoles(sl()));
  sl.registerLazySingleton(() => GetTeamLeads(sl()));

  sl.registerFactory(
    () => UserBloc(
      getUsers: sl(),
      getUserById: sl(),
      createUser: sl(),
      updateUser: sl(),
      deleteUser: sl(),
      activateUser: sl(),
      deactivateUser: sl(),
      resetUserPassword: sl(),
      getTeamMembers: sl(),
      getTeamHierarchy: sl(),
      getRoles: sl(),
      getTeamLeads: sl(),
    ),
  );
}

/// Initialize Finance feature
Future<void> _initFinanceFeature() async {
  if (sl.isRegistered<FinanceBloc>()) return;

  sl.registerLazySingleton<FinanceRemoteDataSource>(
    () => FinanceRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
  );

  sl.registerLazySingleton<FinanceRepository>(
    () => FinanceRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetFinanceSummary(sl()));
  sl.registerLazySingleton(() => GetSalaryConfigs(sl()));
  sl.registerLazySingleton(() => CreateSalaryConfig(sl()));
  sl.registerLazySingleton(() => GetSalaryPayments(sl()));
  sl.registerLazySingleton(() => ProcessSalaryPayment(sl()));
  sl.registerLazySingleton(() => GenerateMonthlyPayroll(sl()));
  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => CreateExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));
  sl.registerLazySingleton(() => ApproveExpense(sl()));
  sl.registerLazySingleton(() => RejectExpense(sl()));
  sl.registerLazySingleton(() => GetExpenseCategories(sl()));
  sl.registerLazySingleton(() => GetRecurringExpenses(sl()));
  sl.registerLazySingleton(() => CreateRecurringExpense(sl()));

  sl.registerFactory(
    () => FinanceBloc(
      getFinanceSummary: sl(),
      getSalaryConfigs: sl(),
      createSalaryConfig: sl(),
      getSalaryPayments: sl(),
      processSalaryPayment: sl(),
      generateMonthlyPayroll: sl(),
      getExpenses: sl(),
      createExpense: sl(),
      approveExpense: sl(),
      rejectExpense: sl(),
      deleteExpense: sl(),
      getExpenseCategories: sl(),
      getRecurringExpenses: sl(),
      createRecurringExpense: sl(),
    ),
  );
}

/// Initialize Cold Calling feature
Future<void> _initColdCallingFeature() async {
  if (sl.isRegistered<ColdCallingBloc>()) return;

  sl.registerLazySingleton<ColdCallingRemoteDataSource>(
    () => ColdCallingRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
  );

  sl.registerLazySingleton<ColdCallingRepository>(
    () => ColdCallingRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetColdCallingData(sl()));
  sl.registerLazySingleton(() => GetColdCallingDataById(sl()));
  sl.registerLazySingleton(() => CreateColdCallingData(sl()));
  sl.registerLazySingleton(() => UpdateColdCallingData(sl()));
  sl.registerLazySingleton(() => DeleteColdCallingData(sl()));
  sl.registerLazySingleton(() => AssignColdCallingData(sl()));
  sl.registerLazySingleton(() => BulkAssignColdCallingData(sl()));
  sl.registerLazySingleton(() => LogColdCall(sl()));
  sl.registerLazySingleton(() => ConvertToLead(sl()));
  sl.registerLazySingleton(() => GetColdCallingStats(sl()));
  sl.registerLazySingleton(() => GetSocieties(sl()));
  sl.registerLazySingleton(() => GetSocietyById(sl()));
  sl.registerLazySingleton(() => CreateSociety(sl()));
  sl.registerLazySingleton(() => DeleteSociety(sl()));
  sl.registerLazySingleton(() => GetFlatOwners(sl()));
  sl.registerLazySingleton(() => CreateFlatOwner(sl()));
  sl.registerLazySingleton(() => DeleteFlatOwner(sl()));
  sl.registerLazySingleton(() => ImportFromSociety(sl()));

  sl.registerFactory(
    () => ColdCallingBloc(
      getColdCallingData: sl(),
      getColdCallingDataById: sl(),
      createColdCallingData: sl(),
      updateColdCallingData: sl(),
      deleteColdCallingData: sl(),
      assignColdCallingData: sl(),
      bulkAssignColdCallingData: sl(),
      logColdCall: sl(),
      convertToLead: sl(),
      getColdCallingStats: sl(),
      getSocieties: sl(),
      getSocietyById: sl(),
      createSociety: sl(),
      deleteSociety: sl(),
      getFlatOwners: sl(),
      createFlatOwner: sl(),
      deleteFlatOwner: sl(),
      importFromSociety: sl(),
    ),
  );
}

/// Initialize Reports feature
Future<void> _initReportsFeature() async {
  if (sl.isRegistered<ReportBloc>()) return;

  sl.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(dio: sl<ApiClient>().dio),
  );

  sl.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetLeadReport(sl()));
  sl.registerLazySingleton(() => GetPerformanceReport(sl()));
  sl.registerLazySingleton(() => GetTeamPerformance(sl()));
  sl.registerLazySingleton(() => GetAttendanceReport(sl()));
  sl.registerLazySingleton(() => GetTeamAttendanceReport(sl()));
  sl.registerLazySingleton(() => ExportLeadReport(sl()));
  sl.registerLazySingleton(() => ExportPerformanceReport(sl()));
  sl.registerLazySingleton(() => ExportAttendanceReport(sl()));

  sl.registerFactory(
    () => ReportBloc(
      getLeadReport: sl(),
      getPerformanceReport: sl(),
      getTeamPerformance: sl(),
      getAttendanceReport: sl(),
      getTeamAttendanceReport: sl(),
      exportLeadReport: sl(),
      exportPerformanceReport: sl(),
      exportAttendanceReport: sl(),
    ),
  );
}

/// Initialize Notifications feature
Future<void> _initNotificationsFeature() async {
  if (sl.isRegistered<NotificationBloc>()) return;

  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetNotifications(sl()));
  sl.registerLazySingleton(() => GetUnreadCount(sl()));
  sl.registerLazySingleton(() => MarkAsRead(sl()));
  sl.registerLazySingleton(() => MarkAllAsRead(sl()));
  sl.registerLazySingleton(() => DeleteNotification(sl()));
  sl.registerLazySingleton(() => GetNotificationSettings(sl()));
  sl.registerLazySingleton(() => UpdateNotificationSettings(sl()));

  sl.registerFactory(
    () => NotificationBloc(
      getNotifications: sl(),
      getUnreadCount: sl(),
      markAsRead: sl(),
      markAllAsRead: sl(),
      deleteNotification: sl(),
      getNotificationSettings: sl(),
      updateNotificationSettings: sl(),
    ),
  );
}

/// Initialize Settings feature
Future<void> _initSettingsFeature() async {
  if (sl.isRegistered<SettingsBloc>()) return;

  sl.registerLazySingleton<SettingsRemoteDataSource>(
    () => SettingsRemoteDataSourceImpl(apiClient: sl()),
  );

  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(secureStorage: sl<SecureStorageService>().storage),
  );

  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
      localAuth: sl(),
    ),
  );

  sl.registerLazySingleton(() => GetProfile(sl()));
  sl.registerLazySingleton(() => UpdateProfile(sl()));
  sl.registerLazySingleton(() => ChangePassword(sl()));
  sl.registerLazySingleton(() => GetAppSettings(sl()));
  sl.registerLazySingleton(() => UpdateAppSettings(sl()));
  sl.registerLazySingleton(() => UploadAvatar(sl()));
  sl.registerLazySingleton(() => CheckBiometricAvailability(sl()));
  sl.registerLazySingleton(() => SetBiometric(sl()));
  sl.registerLazySingleton(() => ClearLocalData(sl()));

  sl.registerFactory(
    () => SettingsBloc(
      getProfile: sl(),
      updateProfile: sl(),
      changePassword: sl(),
      getAppSettings: sl(),
      updateAppSettings: sl(),
      uploadAvatar: sl(),
      checkBiometricAvailability: sl(),
      setBiometric: sl(),
      clearLocalData: sl(),
    ),
  );
}

/// Legacy function for backwards compatibility
/// @deprecated Use initCoreDependencies() instead
Future<void> initDependencies() async {
  await initCoreDependencies();

  // Pre-initialize commonly used features in background
  Future.microtask(() async {
    await ensureFeatureInitialized(AppFeature.dashboard);
    await ensureFeatureInitialized(AppFeature.leads);
  });
}

/// Reset all dependencies (for testing or re-initialization)
Future<void> resetDependencies() async {
  await sl.reset();
  featureRegistry.reset();
  await initCoreDependencies();
}
