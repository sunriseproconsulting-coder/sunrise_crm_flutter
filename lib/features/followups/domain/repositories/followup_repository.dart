import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/followup.dart';

/// Repository interface for follow-ups
abstract class FollowupRepository {
  /// Get paginated follow-ups
  Future<Either<Failure, List<Followup>>> getFollowups({
    required int page,
    int limit = 20,
    FollowupFilter? filter,
  });

  /// Get follow-up by ID
  Future<Either<Failure, Followup>> getFollowupById(int id);

  /// Get today's follow-ups
  Future<Either<Failure, List<Followup>>> getTodayFollowups();

  /// Get overdue follow-ups
  Future<Either<Failure, List<Followup>>> getOverdueFollowups();

  /// Get upcoming follow-ups (next 7 days)
  Future<Either<Failure, List<Followup>>> getUpcomingFollowups();

  /// Get follow-ups for a specific lead
  Future<Either<Failure, List<Followup>>> getLeadFollowups(int leadId);

  /// Create a new follow-up
  Future<Either<Failure, Followup>> createFollowup({
    required int leadId,
    required DateTime scheduledAt,
    required String type,
    required String priority,
    String? notes,
  });

  /// Update a follow-up
  Future<Either<Failure, Followup>> updateFollowup({
    required int id,
    DateTime? scheduledAt,
    String? type,
    String? priority,
    String? notes,
  });

  /// Complete a follow-up
  Future<Either<Failure, Followup>> completeFollowup({
    required int id,
    String? completionNotes,
  });

  /// Cancel a follow-up
  Future<Either<Failure, Followup>> cancelFollowup(int id);

  /// Snooze a follow-up
  Future<Either<Failure, Followup>> snoozeFollowup({
    required int id,
    required DateTime snoozeUntil,
  });

  /// Delete a follow-up
  Future<Either<Failure, void>> deleteFollowup(int id);

  /// Get follow-ups count by status
  Future<Either<Failure, Map<String, int>>> getFollowupCounts();
}
