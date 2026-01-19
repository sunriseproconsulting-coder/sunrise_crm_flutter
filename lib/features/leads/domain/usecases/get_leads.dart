import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/lead.dart';
import '../repositories/lead_repository.dart';

/// Use case to get paginated leads
class GetLeads {
  final LeadRepository repository;

  GetLeads(this.repository);

  Future<Either<Failure, List<Lead>>> call(GetLeadsParams params) async {
    return await repository.getLeads(
      page: params.page,
      limit: params.limit,
      filter: params.filter,
      forceNetwork: params.forceNetwork,
    );
  }
}

/// Parameters for getting leads
class GetLeadsParams extends Equatable {
  final int page;
  final int limit;
  final LeadFilter? filter;
  final bool forceNetwork;

  const GetLeadsParams({
    this.page = 1,
    this.limit = 20,
    this.filter,
    this.forceNetwork = false,
  });

  @override
  List<Object?> get props => [page, limit, filter, forceNetwork];
}
