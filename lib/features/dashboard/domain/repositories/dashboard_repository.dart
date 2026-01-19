import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/dashboard_stats.dart';

/// Dashboard repository interface
abstract class DashboardRepository {
  /// Get dashboard statistics
  Future<Either<Failure, DashboardStats>> getStats();

  /// Get recent activities
  Future<Either<Failure, List<RecentActivity>>> getRecentActivities({
    int limit = 20,
    int offset = 0,
  });

  /// Refresh dashboard data
  Future<Either<Failure, DashboardStats>> refreshStats();
}
