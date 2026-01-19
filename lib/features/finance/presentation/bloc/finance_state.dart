import 'package:equatable/equatable.dart';

import '../../domain/entities/finance.dart';

abstract class FinanceState extends Equatable {
  const FinanceState();

  @override
  List<Object?> get props => [];
}

class FinanceInitial extends FinanceState {}

// Summary States
class FinanceSummaryLoading extends FinanceState {}

class FinanceSummaryLoaded extends FinanceState {
  final FinanceSummary summary;

  const FinanceSummaryLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

class FinanceSummaryError extends FinanceState {
  final String message;

  const FinanceSummaryError(this.message);

  @override
  List<Object?> get props => [message];
}

// Salary Config States
class SalaryConfigsLoading extends FinanceState {}

class SalaryConfigsLoaded extends FinanceState {
  final List<SalaryConfig> configs;
  final FinanceFilter filter;

  const SalaryConfigsLoaded(this.configs, [this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [configs, filter];
}

class SalaryConfigsError extends FinanceState {
  final String message;

  const SalaryConfigsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SalaryConfigCreating extends FinanceState {}

class SalaryConfigCreated extends FinanceState {
  final SalaryConfig config;

  const SalaryConfigCreated(this.config);

  @override
  List<Object?> get props => [config];
}

class SalaryConfigCreateError extends FinanceState {
  final String message;

  const SalaryConfigCreateError(this.message);

  @override
  List<Object?> get props => [message];
}

// Salary Payment States
class SalaryPaymentsLoading extends FinanceState {}

class SalaryPaymentsLoaded extends FinanceState {
  final List<SalaryPayment> payments;
  final FinanceFilter filter;

  const SalaryPaymentsLoaded(this.payments, [this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [payments, filter];
}

class SalaryPaymentsError extends FinanceState {
  final String message;

  const SalaryPaymentsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SalaryPaymentProcessing extends FinanceState {}

class SalaryPaymentProcessed extends FinanceState {
  final SalaryPayment payment;

  const SalaryPaymentProcessed(this.payment);

  @override
  List<Object?> get props => [payment];
}

class SalaryPaymentProcessError extends FinanceState {
  final String message;

  const SalaryPaymentProcessError(this.message);

  @override
  List<Object?> get props => [message];
}

class PayrollGenerating extends FinanceState {}

class PayrollGenerated extends FinanceState {
  final List<SalaryPayment> payments;

  const PayrollGenerated(this.payments);

  @override
  List<Object?> get props => [payments];
}

class PayrollGenerateError extends FinanceState {
  final String message;

  const PayrollGenerateError(this.message);

  @override
  List<Object?> get props => [message];
}

// Expense States
class ExpensesLoading extends FinanceState {}

class ExpensesLoaded extends FinanceState {
  final List<Expense> expenses;
  final FinanceFilter filter;

  const ExpensesLoaded(this.expenses, [this.filter = const FinanceFilter()]);

  @override
  List<Object?> get props => [expenses, filter];
}

class ExpensesError extends FinanceState {
  final String message;

  const ExpensesError(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpenseCreating extends FinanceState {}

class ExpenseCreated extends FinanceState {
  final Expense expense;

  const ExpenseCreated(this.expense);

  @override
  List<Object?> get props => [expense];
}

class ExpenseCreateError extends FinanceState {
  final String message;

  const ExpenseCreateError(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpenseApproving extends FinanceState {}

class ExpenseApproved extends FinanceState {
  final Expense expense;

  const ExpenseApproved(this.expense);

  @override
  List<Object?> get props => [expense];
}

class ExpenseApproveError extends FinanceState {
  final String message;

  const ExpenseApproveError(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpenseRejecting extends FinanceState {}

class ExpenseRejected extends FinanceState {
  final Expense expense;

  const ExpenseRejected(this.expense);

  @override
  List<Object?> get props => [expense];
}

class ExpenseRejectError extends FinanceState {
  final String message;

  const ExpenseRejectError(this.message);

  @override
  List<Object?> get props => [message];
}

class ExpenseDeleting extends FinanceState {}

class ExpenseDeleted extends FinanceState {
  final int expenseId;

  const ExpenseDeleted(this.expenseId);

  @override
  List<Object?> get props => [expenseId];
}

class ExpenseDeleteError extends FinanceState {
  final String message;

  const ExpenseDeleteError(this.message);

  @override
  List<Object?> get props => [message];
}

// Expense Category States
class ExpenseCategoriesLoading extends FinanceState {}

class ExpenseCategoriesLoaded extends FinanceState {
  final List<ExpenseCategory> categories;

  const ExpenseCategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class ExpenseCategoriesError extends FinanceState {
  final String message;

  const ExpenseCategoriesError(this.message);

  @override
  List<Object?> get props => [message];
}

// Recurring Expense States
class RecurringExpensesLoading extends FinanceState {}

class RecurringExpensesLoaded extends FinanceState {
  final List<RecurringExpense> expenses;

  const RecurringExpensesLoaded(this.expenses);

  @override
  List<Object?> get props => [expenses];
}

class RecurringExpensesError extends FinanceState {
  final String message;

  const RecurringExpensesError(this.message);

  @override
  List<Object?> get props => [message];
}

class RecurringExpenseCreating extends FinanceState {}

class RecurringExpenseCreated extends FinanceState {
  final RecurringExpense expense;

  const RecurringExpenseCreated(this.expense);

  @override
  List<Object?> get props => [expense];
}

class RecurringExpenseCreateError extends FinanceState {
  final String message;

  const RecurringExpenseCreateError(this.message);

  @override
  List<Object?> get props => [message];
}
