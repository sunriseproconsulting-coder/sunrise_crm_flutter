import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/lead.dart';
import '../repositories/lead_repository.dart';

/// Use case to get lead by ID
class GetLeadById {
  final LeadRepository repository;

  GetLeadById(this.repository);

  Future<Either<Failure, Lead>> call(int id, {bool forceNetwork = false}) async {
    return await repository.getLeadById(id, forceNetwork: forceNetwork);
  }
}

/// Use case to create a new lead
class CreateLead {
  final LeadRepository repository;

  CreateLead(this.repository);

  Future<Either<Failure, Lead>> call(Lead lead) async {
    return await repository.createLead(lead);
  }
}

/// Use case to update an existing lead
class UpdateLead {
  final LeadRepository repository;

  UpdateLead(this.repository);

  Future<Either<Failure, Lead>> call(Lead lead) async {
    return await repository.updateLead(lead);
  }
}

/// Use case to delete a lead
class DeleteLead {
  final LeadRepository repository;

  DeleteLead(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteLead(id);
  }
}

/// Use case to toggle lead favorite status
class ToggleLeadFavorite {
  final LeadRepository repository;

  ToggleLeadFavorite(this.repository);

  Future<Either<Failure, Lead>> call(int id) async {
    return await repository.toggleFavorite(id);
  }
}

/// Use case to assign lead to user
class AssignLead {
  final LeadRepository repository;

  AssignLead(this.repository);

  Future<Either<Failure, Lead>> call({
    required int leadId,
    required int userId,
  }) async {
    return await repository.assignLead(leadId: leadId, userId: userId);
  }
}

/// Use case to update lead status
class UpdateLeadStatus {
  final LeadRepository repository;

  UpdateLeadStatus(this.repository);

  Future<Either<Failure, Lead>> call({
    required int id,
    required String status,
  }) async {
    return await repository.updateStatus(id: id, status: status);
  }
}

/// Use case to search leads
class SearchLeads {
  final LeadRepository repository;

  SearchLeads(this.repository);

  Future<Either<Failure, List<Lead>>> call(String query) async {
    return await repository.searchLeads(query);
  }
}

/// Use case to get favorite leads
class GetFavoriteLeads {
  final LeadRepository repository;

  GetFavoriteLeads(this.repository);

  Future<Either<Failure, List<Lead>>> call() async {
    return await repository.getFavorites();
  }
}
