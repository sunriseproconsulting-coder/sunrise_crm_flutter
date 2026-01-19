import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/lead.dart';

/// Lead repository interface
abstract class LeadRepository {
  /// Get paginated list of leads
  Future<Either<Failure, List<Lead>>> getLeads({
    required int page,
    int limit = 20,
    LeadFilter? filter,
    bool forceNetwork = false,
  });

  /// Get lead by ID
  Future<Either<Failure, Lead>> getLeadById(int id, {bool forceNetwork = false});

  /// Create a new lead
  Future<Either<Failure, Lead>> createLead(Lead lead);

  /// Update an existing lead
  Future<Either<Failure, Lead>> updateLead(Lead lead);

  /// Delete a lead
  Future<Either<Failure, void>> deleteLead(int id);

  /// Toggle favorite status
  Future<Either<Failure, Lead>> toggleFavorite(int id);

  /// Assign lead to user
  Future<Either<Failure, Lead>> assignLead({
    required int leadId,
    required int userId,
  });

  /// Bulk assign leads
  Future<Either<Failure, void>> bulkAssignLeads({
    required List<int> leadIds,
    required int userId,
  });

  /// Update lead status
  Future<Either<Failure, Lead>> updateStatus({
    required int id,
    required String status,
  });

  /// Get lead sources
  Future<Either<Failure, List<String>>> getSources();

  /// Get lead statuses
  Future<Either<Failure, List<String>>> getStatuses();

  /// Search leads
  Future<Either<Failure, List<Lead>>> searchLeads(String query);

  /// Get favorite leads
  Future<Either<Failure, List<Lead>>> getFavorites();
}
