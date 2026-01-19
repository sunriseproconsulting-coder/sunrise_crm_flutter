// API Constants for Sunrise CRM
// Base URLs and endpoint definitions
// Updated to match PHP backend routes

/// API endpoint constants
class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://sunrisepro.in/app/api';
  static const String devBaseUrl = 'https://sunrisepro.in/app/api'; // Use production API for testing

  // Timeout durations (in milliseconds)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String startup = '/auth/startup'; // Combined endpoint for app startup

  // Health check
  static const String health = '/health';

  // Dashboard
  static const String dashboard = '/dashboard';
  static const String dashboardStats = '/dashboard/stats';
  static const String dashboardRecent = '/dashboard/recent-activities';
  static const String dashboardTeam = '/dashboard/team';
  static const String dashboardPerformance = '/dashboard/performance';

  // Leads - RESTful endpoints
  static const String leads = '/leads';
  static const String leadsPipeline = '/leads/pipeline';
  static const String leadsSearch = '/leads/search';
  static const String leadsBulkAssign = '/leads/bulk-assign';
  static const String leadsBulkUpdate = '/leads/bulk-update';

  // Activities - Action-based endpoints
  static const String activities = '/activities';
  static const String activitiesCall = '/activities/call';
  static const String activitiesWhatsapp = '/activities/whatsapp';
  static const String activitiesSms = '/activities/sms';
  static const String activitiesSiteVisit = '/activities/site-visit';
  static const String activitiesNote = '/activities/note';
  static const String activitiesToday = '/activities/today';
  static const String activityCreate = '/activities';

  // Follow-ups - RESTful endpoints
  static const String followups = '/followups';
  static const String followupsToday = '/followups/today';
  static const String followupsOverdue = '/followups/overdue';
  static const String followupsUpcoming = '/followups';
  static const String followupCreate = '/followups';

  // Lead Queries - RESTful endpoints
  static const String queries = '/queries';
  static const String queriesPending = '/queries/pending';
  static const String queriesRaised = '/queries/raised';
  static const String queryRaise = '/queries';

  // Attendance - RESTful endpoints
  static const String attendance = '/attendance';
  static const String attendanceToday = '/attendance/today';
  static const String attendanceCheckin = '/attendance/checkin';
  static const String attendanceCheckIn = '/attendance/checkin';
  static const String attendanceCheckout = '/attendance/checkout';
  static const String attendanceCheckOut = '/attendance/checkout';
  static const String attendanceReport = '/attendance/report';
  static const String attendanceHistory = '/attendance';
  static const String attendanceSummary = '/attendance/report';
  static const String attendanceTeam = '/attendance';
  static const String attendanceMark = '/attendance/checkin';

  // Leaves - RESTful endpoints
  static const String leaves = '/leaves';
  static const String leaveBalance = '/leaves/balance';
  static const String leaveApply = '/leaves';
  static const String leaveTypes = '/leaves/types';

  // Users - RESTful endpoints
  static const String users = '/users';
  static const String userCreate = '/users';
  static const String userUpdate = '/users';
  static const String userDelete = '/users';
  static const String userRoles = '/users/roles';

  // Salary Management (Finance)
  static const String salaryConfig = '/salary/config';
  static const String salaryConfigs = '/salary/config';
  static const String salaryPayments = '/salary/payments';
  static const String salarySummary = '/salary/summary';

  // Expense Management (Finance)
  static const String expenses = '/expenses';
  static const String expenseCategories = '/expenses/categories';
  static const String expensesSummary = '/expenses/summary';
  static const String expensesRecurring = '/expenses/recurring';
  static const String recurringExpenses = '/expenses/recurring';
  static const String expensesReminders = '/expenses/reminders';

  // Cold Calling - RESTful endpoints
  static const String coldCalling = '/coldcalling';
  static const String coldCallingBulkAssign = '/coldcalling/bulk-assign';
  static const String coldCallingExport = '/coldcalling/export';
  static const String coldCallingEmployees = '/coldcalling/employees';

  // Societies - RESTful endpoints
  static const String societies = '/societies';
  static const String societiesExport = '/societies/export';
  static const String flatOwners = '/societies/owners';

  // Reports - RESTful endpoints
  static const String reportsLeads = '/reports/leads';
  static const String reportsPerformance = '/reports/performance';
  static const String reportsAttendance = '/reports/attendance';
  static const String reportsFinancial = '/reports/financial';
  static const String reportsExport = '/reports/export';
  // Legacy aliases for compatibility
  static const String reportLeads = '/reports/leads';
  static const String reportPerformance = '/reports/performance';
  static const String reportTeamPerformance = '/reports/performance';
  static const String reportAttendance = '/reports/attendance';
  static const String reportTeamAttendance = '/reports/attendance';
  static const String reportExportLeads = '/reports/export';
  static const String reportExportPerformance = '/reports/export';
  static const String reportExportAttendance = '/reports/export';

  // Notifications - RESTful endpoints
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static const String notificationsSubscribe = '/notifications/subscribe';
  static const String notificationSettings = '/settings';

  // Documents/File uploads
  static const String documentsUpload = '/documents/upload';
  static const String uploadImage = '/documents/upload';
  static const String uploadDocument = '/documents/upload';

  // Settings
  static const String settings = '/settings';

  // Templates
  static const String templates = '/templates';

  // Import (Admin)
  static const String importUpload = '/import/upload';
  static const String importProcess = '/import/process';
  static const String importBatches = '/import/batches';

  // ==================== DYNAMIC ENDPOINT BUILDERS ====================

  // Lead endpoints
  static String leadDetail(int id) => '/leads/$id';
  static String leadTimeline(int id) => '/leads/$id/timeline';
  static String leadAssign(int id) => '/leads/$id/assign';
  static String leadFavourite(int id) => '/leads/$id/favourite';

  // Followup endpoints
  static String followupDetail(int id) => '/followups/$id';
  static String followupComplete(int id) => '/followups/$id/complete';
  static String followupSnooze(int id) => '/followups/$id/snooze';

  // Query endpoints
  static String queryDetail(int id) => '/queries/$id';
  static String queryReply(int id) => '/queries/$id/reply';
  static String queryClose(int id) => '/queries/$id/close';
  static String queriesForLead(int leadId) => '/queries/lead/$leadId';
  static String queryCount(int leadId) => '/queries/count/$leadId';

  // Leave endpoints
  static String leaveDetail(int id) => '/leaves/$id';
  static String leaveApprove(int id) => '/leaves/$id/approve';
  static String leaveReject(int id) => '/leaves/$id/reject';

  // User endpoints
  static String userDetail(int id) => '/users/$id';
  static String userPerformance(int id) => '/users/$id/performance';
  static String userTeam(int id) => '/users/team/$id';
  static String userActivate(int id) => '/users/$id/activate';

  // Attendance endpoints
  static String attendanceUserHistory(int userId) => '/attendance/user/$userId';

  // Activity endpoints
  static String activitiesForLead(int leadId) => '/activities/lead/$leadId';

  // Notification endpoints
  static String notificationMarkRead(int id) => '/notifications/$id/read';
  static String notificationDelete(int id) => '/notifications/$id';

  // Salary endpoints
  static String salaryConfigDetail(int id) => '/salary/config/$id';
  static String salaryCalculate(int id) => '/salary/calculate/$id';

  // Expense endpoints
  static String expenseDetail(int id) => '/expenses/$id';
  static String expenseCategoryDetail(int id) => '/expenses/categories/$id';
  static String expenseRecurringDetail(int id) => '/expenses/recurring/$id';
  static String expenseRecurringMarkPaid(int id) => '/expenses/recurring/$id/paid';

  // Cold calling endpoints
  static String coldCallingDetail(int id) => '/coldcalling/$id';

  // Society endpoints
  static String societyDetail(int id) => '/societies/$id';
  static String societyOwners(int societyId) => '/societies/$societyId/owners';
  static String societyOwnerDetail(int ownerId) => '/societies/owners/$ownerId';

  // Document endpoints
  static String documentDetail(int id) => '/documents/$id';
  static String documentsForLead(int leadId) => '/documents/lead/$leadId';
}

/// Storage keys for local storage
class StorageKeys {
  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userData = 'user_data';
  static const String themeMode = 'theme_mode';
  static const String isFirstLaunch = 'is_first_launch';
  static const String biometricEnabled = 'biometric_enabled';
  static const String lastSyncTime = 'last_sync_time';
  static const String offlineQueue = 'offline_queue';
  static const String lastLoggedInUserId = 'last_logged_in_user_id';
}
