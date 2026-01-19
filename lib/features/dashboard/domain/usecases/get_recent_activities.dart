import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/dashboard_stats.dart';
import '../repositories/dashboard_repository.dart';

/// Use case to get recent activities
class GetRecentActivities {
  final DashboardRepository repository;

  GetRecentActivities(this.repository);

  Future<Either<Failure, List<RecentActivity>>> call({
    int limit = 20,
    int offset = 0,
  }) async {
    return await repository.getRecentActivities(
      limit: limit,
      offset: offset,
    );
  }
}
