import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/finance.dart';

abstract class FinanceRepository {
  // Salary Config
  Future<Either<Failure, List<SalaryConfig>>> getSalaryConfigs(FinanceFilter filter);
  Future<Either<Failure, SalaryConfig>> getSalaryConfigById(int id);
  Future<Either<Failure, SalaryConfig>> createSalaryConfig({
    required int userId,
    required String paymentType,
    required double baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    required DateTime effectiveFrom,
  });
  Future<Either<Failure, SalaryConfig>> updateSalaryConfig({
    required int id,
    String? paymentType,
    double? baseSalary,
    double? commissionRate,
    double? targetAmount,
    double? incentiveRate,
    DateTime? effectiveTo,
  });
  Future<Either<Failure, void>> deleteSalaryConfig(int id);

  // Salary Payments
  Future<Either<Failure, List<SalaryPayment>>> getSalaryPayments(FinanceFilter filter);
  Future<Either<Failure, SalaryPayment>> getSalaryPaymentById(int id);
  Future<Either<Failure, SalaryPayment>> createSalaryPayment({
    required int userId,
    required int month,
    required int year,
  });
  Future<Either<Failure, SalaryPayment>> processSalaryPayment({
    required int id,
    required String paymentMode,
    String? transactionRef,
    String? remarks,
  });
  Future<Either<Failure, void>> cancelSalaryPayment(int id);
  Future<Either<Failure, List<SalaryPayment>>> generateMonthlyPayroll(int month, int year);

  // Expenses
  Future<Either<Failure, List<Expense>>> getExpenses(FinanceFilter filter);
  Future<Either<Failure, Expense>> getExpenseById(int id);
  Future<Either<Failure, Expense>> createExpense({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required DateTime date,
    String? receiptUrl,
  });
  Future<Either<Failure, Expense>> updateExpense({
    required int id,
    int? categoryId,
    String? title,
    String? description,
    double? amount,
    DateTime? date,
    String? receiptUrl,
  });
  Future<Either<Failure, void>> deleteExpense(int id);
  Future<Either<Failure, Expense>> approveExpense(int id, String? remarks);
  Future<Either<Failure, Expense>> rejectExpense(int id, String? remarks);

  // Expense Categories
  Future<Either<Failure, List<ExpenseCategory>>> getExpenseCategories();
  Future<Either<Failure, ExpenseCategory>> createExpenseCategory({
    required String name,
    String? description,
    String? icon,
  });
  Future<Either<Failure, void>> deleteExpenseCategory(int id);

  // Recurring Expenses
  Future<Either<Failure, List<RecurringExpense>>> getRecurringExpenses();
  Future<Either<Failure, RecurringExpense>> createRecurringExpense({
    required int categoryId,
    required String title,
    String? description,
    required double amount,
    required String frequency,
    required int dayOfMonth,
    required DateTime startDate,
    DateTime? endDate,
  });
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
  });
  Future<Either<Failure, void>> deleteRecurringExpense(int id);

  // Summary
  Future<Either<Failure, FinanceSummary>> getFinanceSummary(int month, int year);
}
