import 'package:equatable/equatable.dart';

import '../../domain/entities/finance.dart';

abstract class FinanceEvent extends Equatable {
  const FinanceEvent();

  @override
  List<Object?> get props => [];
}

// Summary Events
class LoadFinanceSummary extends FinanceEvent {
  final int month;
  final int year;

  const LoadFinanceSummary({required this.month, required this.year});

  @override
  List<Object?> get props => [month, year];
}

// Salary Config Events
class LoadSalaryConfigs extends FinanceEvent {
  final FinanceFilter filter;

  const LoadSalaryConfigs([this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [filter];
}

class CreateSalaryConfigEvent extends FinanceEvent {
  final int userId;
  final String paymentType;
  final double baseSalary;
  final double? commissionRate;
  final double? targetAmount;
  final double? incentiveRate;
  final DateTime effectiveFrom;

  const CreateSalaryConfigEvent({
    required this.userId,
    required this.paymentType,
    required this.baseSalary,
    this.commissionRate,
    this.targetAmount,
    this.incentiveRate,
    required this.effectiveFrom,
  });

  @override
  List<Object?> get props => [
        userId,
        paymentType,
        baseSalary,
        commissionRate,
        targetAmount,
        incentiveRate,
        effectiveFrom,
      ];
}

// Salary Payment Events
class LoadSalaryPayments extends FinanceEvent {
  final FinanceFilter filter;

  const LoadSalaryPayments([this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [filter];
}

class ProcessSalaryPaymentEvent extends FinanceEvent {
  final int paymentId;
  final String paymentMode;
  final String? transactionRef;
  final String? remarks;

  const ProcessSalaryPaymentEvent({
    required this.paymentId,
    required this.paymentMode,
    this.transactionRef,
    this.remarks,
  });

  @override
  List<Object?> get props => [paymentId, paymentMode, transactionRef, remarks];
}

class GeneratePayrollEvent extends FinanceEvent {
  final int month;
  final int year;

  const GeneratePayrollEvent({required this.month, required this.year});

  @override
  List<Object?> get props => [month, year];
}

// Expense Events
class LoadExpenses extends FinanceEvent {
  final FinanceFilter filter;

  const LoadExpenses([this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [filter];
}

class CreateExpenseEvent extends FinanceEvent {
  final int categoryId;
  final String title;
  final String? description;
  final double amount;
  final DateTime date;
  final String? receiptUrl;

  const CreateExpenseEvent({
    required this.categoryId,
    required this.title,
    this.description,
    required this.amount,
    required this.date,
    this.receiptUrl,
  });

  @override
  List<Object?> get props => [categoryId, title, description, amount, date, receiptUrl];
}

class ApproveExpenseEvent extends FinanceEvent {
  final int expenseId;
  final String? remarks;

  const ApproveExpenseEvent(this.expenseId, [this.remarks]);

  @override
  List<Object?> get props => [expenseId, remarks];
}

class RejectExpenseEvent extends FinanceEvent {
  final int expenseId;
  final String? remarks;

  const RejectExpenseEvent(this.expenseId, [this.remarks]);

  @override
  List<Object?> get props => [expenseId, remarks];
}

class DeleteExpenseEvent extends FinanceEvent {
  final int expenseId;

  const DeleteExpenseEvent(this.expenseId);

  @override
  List<Object?> get props => [expenseId];
}

// Expense Category Events
class LoadExpenseCategories extends FinanceEvent {
  const LoadExpenseCategories();
}

// Recurring Expense Events
class LoadRecurringExpenses extends FinanceEvent {
  const LoadRecurringExpenses();
}

class CreateRecurringExpenseEvent extends FinanceEvent {
  final int categoryId;
  final String title;
  final String? description;
  final double amount;
  final String frequency;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;

  const CreateRecurringExpenseEvent({
    required this.categoryId,
    required this.title,
    this.description,
    required this.amount,
    required this.frequency,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [
        categoryId,
        title,
        description,
        amount,
        frequency,
        dayOfMonth,
        startDate,
        endDate,
      ];
}
