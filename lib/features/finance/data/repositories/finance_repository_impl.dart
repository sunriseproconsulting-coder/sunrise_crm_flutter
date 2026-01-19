import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/finance.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/finance_remote_datasource.dart';

class FinanceRepositoryImpl implements FinanceRepository {
  final FinanceRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  FinanceRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<SalaryConfig>>> getSalaryConfigs(FinanceFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final configs = await remoteDataSource.getSalaryConfigs(filter);
        return Right(configs);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryConfig>> getSalaryConfigById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final config = await remoteDataSource.getSalaryConfigById(id);
        return Right(config);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryConfig>> createSalaryConfig({
    required int userId,
    required String paymentType,
    required double baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    required DateTime effectiveFrom,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final config = await remoteDataSource.createSalaryConfig({
          'user_id': userId,
          'payment_type': paymentType,
          'base_salary': baseSalary,
          if (commissionRate != null) 'commission_rate': commissionRate,
          if (targetAmount != null) 'target_amount': targetAmount,
          if (incentiveRate != null) 'incentive_rate': incentiveRate,
          'effective_from': effectiveFrom.toIso8601String().split('T')[0],
        });
        return Right(config);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryConfig>> updateSalaryConfig({
    required int id,
    String? paymentType,
    double? baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    DateTime? effectiveTo,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final config = await remoteDataSource.updateSalaryConfig(id, {
          if (paymentType != null) 'payment_type': paymentType,
          if (baseSalary != null) 'base_salary': baseSalary,
          if (commissionRate != null) 'commission_rate': commissionRate,
          if (targetAmount != null) 'target_amount': targetAmount,
          if (incentiveRate != null) 'incentive_rate': incentiveRate,
          if (effectiveTo != null) 'effective_to': effectiveTo.toIso8601String().split('T')[0],
        });
        return Right(config);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteSalaryConfig(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteSalaryConfig(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<SalaryPayment>>> getSalaryPayments(FinanceFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final payments = await remoteDataSource.getSalaryPayments(filter);
        return Right(payments);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryPayment>> getSalaryPaymentById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final payment = await remoteDataSource.getSalaryPaymentById(id);
        return Right(payment);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryPayment>> createSalaryPayment({
    required int userId,
    required int month,
    required int year,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final payment = await remoteDataSource.createSalaryPayment({
          'user_id': userId,
          'month': month,
          'year': year,
        });
        return Right(payment);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, SalaryPayment>> processSalaryPayment({
    required int id,
    required String paymentMode,
    String? transactionRef,
    String? remarks,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final payment = await remoteDataSource.processSalaryPayment(id, {
          'payment_mode': paymentMode,
          if (transactionRef != null) 'transaction_ref': transactionRef,
          if (remarks != null) 'remarks': remarks,
        });
        return Right(payment);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelSalaryPayment(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.cancelSalaryPayment(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<SalaryPayment>>> generateMonthlyPayroll(int month, int year) async {
    if (await networkInfo.isConnected) {
      try {
        final payments = await remoteDataSource.generateMonthlyPayroll(month, year);
        return Right(payments);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpenses(FinanceFilter filter) async {
    if (await networkInfo.isConnected) {
      try {
        final expenses = await remoteDataSource.getExpenses(filter);
        return Right(expenses);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Expense>> getExpenseById(int id) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.getExpenseById(id);
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Expense>> createExpense({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required DateTime date,
    String? receiptUrl,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.createExpense({
          'category_id': categoryId,
          'title': title,
          if (description != null) 'description': description,
          'amount': amount,
          'date': date.toIso8601String().split('T')[0],
          if (receiptUrl != null) 'receipt_url': receiptUrl,
        });
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense({
    required int id,
    int? categoryId,
    String? title,
    String? description,
    double? amount,
    DateTime? date,
    String? receiptUrl,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.updateExpense(id, {
          if (categoryId != null) 'category_id': categoryId,
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (amount != null) 'amount': amount,
          if (date != null) 'date': date.toIso8601String().split('T')[0],
          if (receiptUrl != null) 'receipt_url': receiptUrl,
        });
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteExpense(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Expense>> approveExpense(int id, String? remarks) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.approveExpense(id, remarks);
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Expense>> rejectExpense(int id, String? remarks) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.rejectExpense(id, remarks);
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories() async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getExpenseCategories();
        return Right(categories);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, ExpenseCategory>> createExpenseCategory({
    required String name,
    String? description,
    String? icon,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final category = await remoteDataSource.createExpenseCategory({
          'name': name,
          if (description != null) 'description': description,
          if (icon != null) 'icon': icon,
        });
        return Right(category);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpenseCategory(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteExpenseCategory(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<RecurringExpense>>> getRecurringExpenses() async {
    if (await networkInfo.isConnected) {
      try {
        final expenses = await remoteDataSource.getRecurringExpenses();
        return Right(expenses);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, RecurringExpense>> createRecurringExpense({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required String frequency,
    required int dayOfMonth,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.createRecurringExpense({
          'category_id': categoryId,
          'title': title,
          if (description != null) 'description': description,
          'amount': amount,
          'frequency': frequency,
          'day_of_month': dayOfMonth,
          'start_date': startDate.toIso8601String().split('T')[0],
          if (endDate != null) 'end_date': endDate.toIso8601String().split('T')[0],
        });
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, RecurringExpense>> updateRecurringExpense({
    required int id,
    int? categoryId,
    String? title,
    String? description,
    double? amount,
    String? frequency,
    int? dayOfMonth,
    DateTime? endDate,
    bool? isActive,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final expense = await remoteDataSource.updateRecurringExpense(id, {
          if (categoryId != null) 'category_id': categoryId,
          if (title != null) 'title': title,
          if (description != null) 'description': description,
          if (amount != null) 'amount': amount,
          if (frequency != null) 'frequency': frequency,
          if (dayOfMonth != null) 'day_of_month': dayOfMonth,
          if (endDate != null) 'end_date': endDate.toIso8601String().split('T')[0],
          if (isActive != null) 'is_active': isActive ? 1 : 0,
        });
        return Right(expense);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecurringExpense(int id) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteRecurringExpense(id);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, FinanceSummary>> getFinanceSummary(int month, int year) async {
    if (await networkInfo.isConnected) {
      try {
        final summary = await remoteDataSource.getFinanceSummary(month, year);
        return Right(summary);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
