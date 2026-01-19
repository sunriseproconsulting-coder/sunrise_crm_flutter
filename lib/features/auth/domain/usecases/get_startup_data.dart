import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/user_model.dart';
import '../repositories/auth_repository.dart';

/// Use case to get startup data (user + dashboard + notifications)
/// This reduces multiple API calls at app startup to a single call
class GetStartupData {
  final AuthRepository repository;

  GetStartupData(this.repository);

  Future<Either<Failure, StartupResponseModel>> call() async {
    return await repository.getStartupData();
  }
}
