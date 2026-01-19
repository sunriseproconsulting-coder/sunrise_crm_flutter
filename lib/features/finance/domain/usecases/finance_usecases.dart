import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/finance.dart';
import '../repositories/finance_repository.dart';

// Salary Config Use Cases
class GetSalaryConfigs {
  final FinanceRepository repository;
  GetSalaryConfigs(this.repository);

  Future<Either<Failure, List<SalaryConfig>>> call(FinanceFilter filter) {
    return repository.getSalaryConfigs(filter);
  }
}

class GetSalaryConfigById {
  final FinanceRepository repository;
  GetSalaryConfigById(this.repository);

  Future<Either<Failure, SalaryConfig>> call(int id) {
    return repository.getSalaryConfigById(id);
  }
}

class CreateSalaryConfig {
  final FinanceRepository repository;
  CreateSalaryConfig(this.repository);

  Future<Either<Failure, SalaryConfig>> call({
    required int userId,
    required String paymentType,
    required double baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    required DateTime effectiveFrom,
  }) {
    return repository.createSalaryConfig(
      userId: userId,
      paymentType: paymentType,
      baseSalary: baseSalary,
      commissionRate: commissionRate,
      targetAmount: targetAmount,
      incentiveRate: incentiveRate,
      effectiveFrom: effectiveFrom,
    );
  }
}

class UpdateSalaryConfig {
  final FinanceRepository repository;
  UpdateSalaryConfig(this.repository);

  Future<Either<Failure, SalaryConfig>> call({
    required int id,
    String? paymentType,
    double? baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    DateTime? effectiveTo,
  }) {
    return repository.updateSalaryConfig(
      id: id,
      paymentType: paymentType,
      baseSalary: baseSalary,
      commissionRate: commissionRate,
      targetAmount: targetAmount,
      incentiveRate: incentiveRate,
      effectiveTo: effectiveTo,
    );
  }
}

// Salary Payment Use Cases
class GetSalaryPayments {
  final FinanceRepository repository;
  GetSalaryPayments(this.repository);

  Future<Either<Failure, List<SalaryPayment>>> call(FinanceFilter filter) {
    return repository.getSalaryPayments(filter);
  }
}

class CreateSalaryPayment {
  final FinanceRepository repository;
  CreateSalaryPayment(this.repository);

  Future<Either<Failure, SalaryPayment>> call({
    required int userId,
    required int month,
    required int year,
  }) {
    return repository.createSalaryPayment(
      userId: userId,
      month: month,
      year: year,
    );
  }
}

class ProcessSalaryPayment {
  final FinanceRepository repository;
  ProcessSalaryPayment(this.repository);

  Future<Either<Failure, SalaryPayment>> call({
    required int id,
    required String paymentMode,
    String? transactionRef,
    String? remarks,
  }) {
    return repository.processSalaryPayment(
      id: id,
      paymentMode: paymentMode,
      transactionRef: transactionRef,
      remarks: remarks,
    );
  }
}

class GenerateMonthlyPayroll {
  final FinanceRepository repository;
  GenerateMonthlyPayroll(this.repository);

  Future<Either<Failure, List<SalaryPayment>>> call(int month, int year) {
    return repository.generateMonthlyPayroll(month, year);
  }
}

// Expense Use Cases
class GetExpenses {
  final FinanceRepository repository;
  GetExpenses(this.repository);

  Future<Either<Failure, List<Expense>>> call(FinanceFilter filter) {
    return repository.getExpenses(filter);
  }
}

class CreateExpense {
  final FinanceRepository repository;
  CreateExpense(this.repository);

  Future<Either<Failure, Expense>> call({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required DateTime date,
    String? receiptUrl,
  }) {
    return repository.createExpense(
      categoryId: categoryId,
      title: title,
      description: description,
      amount: amount,
      date: date,
      receiptUrl: receiptUrl,
    );
  }
}

class UpdateExpense {
  final FinanceRepository repository;
  UpdateExpense(this.repository);

  Future<Either<Failure, Expense>> call({
    required int id,
    int? categoryId,
    String? title,
    String? description,
    double? amount,
    DateTime? date,
    String? receiptUrl,
  }) {
    return repository.updateExpense(
      id: id,
      categoryId: categoryId,
      title: title,
      description: description,
      amount: amount,
      date: date,
      receiptUrl: receiptUrl,
    );
  }
}

class DeleteExpense {
  final FinanceRepository repository;
  DeleteExpense(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteExpense(id);
  }
}

class ApproveExpense {
  final FinanceRepository repository;
  ApproveExpense(this.repository);

  Future<Either<Failure, Expense>> call(int id, String? remarks) {
    return repository.approveExpense(id, remarks);
  }
}

class RejectExpense {
  final FinanceRepository repository;
  RejectExpense(this.repository);

  Future<Either<Failure, Expense>> call(int id, String? remarks) {
    return repository.rejectExpense(id, remarks);
  }
}

// Expense Category Use Cases
class GetExpenseCategories {
  final FinanceRepository repository;
  GetExpenseCategories(this.repository);

  Future<Either<Failure, List<ExpenseCategory>>> call() {
    return repository.getExpenseCategories();
  }
}

class CreateExpenseCategory {
  final FinanceRepository repository;
  CreateExpenseCategory(this.repository);

  Future<Either<Failure, ExpenseCategory>> call({
    required String name,
    String? description,
    String? icon,
  }) {
    return repository.createExpenseCategory(
      name: name,
      description: description,
      icon: icon,
    );
  }
}

// Recurring Expense Use Cases
class GetRecurringExpenses {
  final FinanceRepository repository;
  GetRecurringExpenses(this.repository);

  Future<Either<Failure, List<RecurringExpense>>> call() {
    return repository.getRecurringExpenses();
  }
}

class CreateRecurringExpense {
  final FinanceRepository repository;
  CreateRecurringExpense(this.repository);

  Future<Either<Failure, RecurringExpense>> call({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required String frequency,
    required int dayOfMonth,
    required DateTime startDate,
    DateTime? endDate,
  }) {
    return repository.createRecurringExpense(
      categoryId: categoryId,
      title: title,
      description: description,
      amount: amount,
      frequency: frequency,
      dayOfMonth: dayOfMonth,
      startDate: startDate,
      endDate: endDate,
    );
  }
}

class UpdateRecurringExpense {
  final FinanceRepository repository;
  UpdateRecurringExpense(this.repository);

  Future<Either<Failure, RecurringExpense>> call({
    required int id,
    int? categoryId,
    String? title,
    String? description,
    double? amount,
    String? frequency,
    int? dayOfMonth,
    DateTime? endDate,
    bool? isActive,
  }) {
    return repository.updateRecurringExpense(
      id: id,
      categoryId: categoryId,
      title: title,
      description: description,
      amount: amount,
      frequency: frequency,
      dayOfMonth: dayOfMonth,
      endDate: endDate,
      isActive: isActive,
    );
  }
}

// Summary Use Cases
class GetFinanceSummary {
  final FinanceRepository repository;
  GetFinanceSummary(this.repository);

  Future<Either<Failure, FinanceSummary>> call(int month, int year) {
    return repository.getFinanceSummary(month, year);
  }
}
