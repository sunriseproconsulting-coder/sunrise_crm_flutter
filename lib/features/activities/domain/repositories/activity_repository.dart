import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/activity.dart';

/// Repository interface for activities
abstract class ActivityRepository {
  /// Get paginated activities
  Future<Either<Failure, List<Activity>>> getActivities({
    required int page,
    int limit = 20,
    ActivityFilter? filter,
  });

  /// Get activity by ID
  Future<Either<Failure, Activity>> getActivityById(int id);

  /// Get activities for a specific lead
  Future<Either<Failure, List<Activity>>> getLeadActivities(int leadId);

  /// Log a phone call
  Future<Either<Failure, Activity>> logCall({
    required int leadId,
    required int duration,
    required String outcome,
    String? notes,
  });

  /// Log a WhatsApp message
  Future<Either<Failure, Activity>> logWhatsApp({
    required int leadId,
    String? notes,
  });

  /// Log an SMS
  Future<Either<Failure, Activity>> logSms({
    required int leadId,
    String? notes,
  });

  /// Log an email
  Future<Either<Failure, Activity>> logEmail({
    required int leadId,
    String? notes,
  });

  /// Log a site visit
  Future<Either<Failure, Activity>> logSiteVisit({
    required int leadId,
    String? notes,
    String? location,
    double? latitude,
    double? longitude,
    List<String>? images,
  });

  /// Log a meeting
  Future<Either<Failure, Activity>> logMeeting({
    required int leadId,
    String? notes,
    String? location,
  });

  /// Log a general note
  Future<Either<Failure, Activity>> logNote({
    required int leadId,
    required String notes,
  });

  /// Delete an activity
  Future<Either<Failure, void>> deleteActivity(int id);

  /// Get today's activities for current user
  Future<Either<Failure, List<Activity>>> getTodayActivities();

  /// Get activity statistics for a date range
  Future<Either<Failure, Map<String, int>>> getActivityStats({
    DateTime? startDate,
    DateTime? endDate,
  });
}
