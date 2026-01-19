import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/finance_usecases.dart';
import 'finance_event.dart';
import 'finance_state.dart';

class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  final GetFinanceSummary getFinanceSummary;
  final GetSalaryConfigs getSalaryConfigs;
  final CreateSalaryConfig createSalaryConfig;
  final GetSalaryPayments getSalaryPayments;
  final ProcessSalaryPayment processSalaryPayment;
  final GenerateMonthlyPayroll generateMonthlyPayroll;
  final GetExpenses getExpenses;
  final CreateExpense createExpense;
  final ApproveExpense approveExpense;
  final RejectExpense rejectExpense;
  final DeleteExpense deleteExpense;
  final GetExpenseCategories getExpenseCategories;
  final GetRecurringExpenses getRecurringExpenses;
  final CreateRecurringExpense createRecurringExpense;

  FinanceBloc({
    required this.getFinanceSummary,
    required this.getSalaryConfigs,
    required this.createSalaryConfig,
    required this.getSalaryPayments,
    required this.processSalaryPayment,
    required this.generateMonthlyPayroll,
    required this.getExpenses,
    required this.createExpense,
    required this.approveExpense,
    required this.rejectExpense,
    required this.deleteExpense,
    required this.getExpenseCategories,
    required this.getRecurringExpenses,
    required this.createRecurringExpense,
  }) : super(FinanceInitial()) {
    on<LoadFinanceSummary>(_onLoadFinanceSummary);
    on<LoadSalaryConfigs>(_onLoadSalaryConfigs);
    on<CreateSalaryConfigEvent>(_onCreateSalaryConfig);
    on<LoadSalaryPayments>(_onLoadSalaryPayments);
    on<ProcessSalaryPaymentEvent>(_onProcessSalaryPayment);
    on<GeneratePayrollEvent>(_onGeneratePayroll);
    on<LoadExpenses>(_onLoadExpenses);
    on<CreateExpenseEvent>(_onCreateExpense);
    on<ApproveExpenseEvent>(_onApproveExpense);
    on<RejectExpenseEvent>(_onRejectExpense);
    on<DeleteExpenseEvent>(_onDeleteExpense);
    on<LoadExpenseCategories>(_onLoadExpenseCategories);
    on<LoadRecurringExpenses>(_onLoadRecurringExpenses);
    on<CreateRecurringExpenseEvent>(_onCreateRecurringExpense);
  }

  Future<void> _onLoadFinanceSummary(
    LoadFinanceSummary event,
    Emitter<FinanceState> emit,
  ) async {
    emit(FinanceSummaryLoading());
    final result = await getFinanceSummary(event.month, event.year);
    result.fold(
      (failure) => emit(FinanceSummaryError(failure.message)),
      (summary) => emit(FinanceSummaryLoaded(summary)),
    );
  }

  Future<void> _onLoadSalaryConfigs(
    LoadSalaryConfigs event,
    Emitter<FinanceState> emit,
  ) async {
    emit(SalaryConfigsLoading());
    final result = await getSalaryConfigs(event.filter);
    result.fold(
      (failure) => emit(SalaryConfigsError(failure.message)),
      (configs) => emit(SalaryConfigsLoaded(configs, event.filter)),
    );
  }

  Future<void> _onCreateSalaryConfig(
    CreateSalaryConfigEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(SalaryConfigCreating());
    final result = await createSalaryConfig(
      userId: event.userId,
      paymentType: event.paymentType,
      baseSalary: event.baseSalary,
      commissionRate: event.commissionRate,
      targetAmount: event.targetAmount,
      incentiveRate: event.incentiveRate,
      effectiveFrom: event.effectiveFrom,
    );
    result.fold(
      (failure) => emit(SalaryConfigCreateError(failure.message)),
      (config) => emit(SalaryConfigCreated(config)),
    );
  }

  Future<void> _onLoadSalaryPayments(
    LoadSalaryPayments event,
    Emitter<FinanceState> emit,
  ) async {
    emit(SalaryPaymentsLoading());
    final result = await getSalaryPayments(event.filter);
    result.fold(
      (failure) => emit(SalaryPaymentsError(failure.message)),
      (payments) => emit(SalaryPaymentsLoaded(payments, event.filter)),
    );
  }

  Future<void> _onProcessSalaryPayment(
    ProcessSalaryPaymentEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(SalaryPaymentProcessing());
    final result = await processSalaryPayment(
      id: event.paymentId,
      paymentMode: event.paymentMode,
      transactionRef: event.transactionRef,
      remarks: event.remarks,
    );
    result.fold(
      (failure) => emit(SalaryPaymentProcessError(failure.message)),
      (payment) => emit(SalaryPaymentProcessed(payment)),
    );
  }

  Future<void> _onGeneratePayroll(
    GeneratePayrollEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(PayrollGenerating());
    final result = await generateMonthlyPayroll(event.month, event.year);
    result.fold(
      (failure) => emit(PayrollGenerateError(failure.message)),
      (payments) => emit(PayrollGenerated(payments)),
    );
  }

  Future<void> _onLoadExpenses(
    LoadExpenses event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpensesLoading());
    final result = await getExpenses(event.filter);
    result.fold(
      (failure) => emit(ExpensesError(failure.message)),
      (expenses) => emit(ExpensesLoaded(expenses, event.filter)),
    );
  }

  Future<void> _onCreateExpense(
    CreateExpenseEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpenseCreating());
    final result = await createExpense(
      categoryId: event.categoryId,
      title: event.title,
      description: event.description,
      amount: event.amount,
      date: event.date,
      receiptUrl: event.receiptUrl,
    );
    result.fold(
      (failure) => emit(ExpenseCreateError(failure.message)),
      (expense) => emit(ExpenseCreated(expense)),
    );
  }

  Future<void> _onApproveExpense(
    ApproveExpenseEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpenseApproving());
    final result = await approveExpense(event.expenseId, event.remarks);
    result.fold(
      (failure) => emit(ExpenseApproveError(failure.message)),
      (expense) => emit(ExpenseApproved(expense)),
    );
  }

  Future<void> _onRejectExpense(
    RejectExpenseEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpenseRejecting());
    final result = await rejectExpense(event.expenseId, event.remarks);
    result.fold(
      (failure) => emit(ExpenseRejectError(failure.message)),
      (expense) => emit(ExpenseRejected(expense)),
    );
  }

  Future<void> _onDeleteExpense(
    DeleteExpenseEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpenseDeleting());
    final result = await deleteExpense(event.expenseId);
    result.fold(
      (failure) => emit(ExpenseDeleteError(failure.message)),
      (_) => emit(ExpenseDeleted(event.expenseId)),
    );
  }

  Future<void> _onLoadExpenseCategories(
    LoadExpenseCategories event,
    Emitter<FinanceState> emit,
  ) async {
    emit(ExpenseCategoriesLoading());
    final result = await getExpenseCategories();
    result.fold(
      (failure) => emit(ExpenseCategoriesError(failure.message)),
      (categories) => emit(ExpenseCategoriesLoaded(categories)),
    );
  }

  Future<void> _onLoadRecurringExpenses(
    LoadRecurringExpenses event,
    Emitter<FinanceState> emit,
  ) async {
    emit(RecurringExpensesLoading());
    final result = await getRecurringExpenses();
    result.fold(
      (failure) => emit(RecurringExpensesError(failure.message)),
      (expenses) => emit(RecurringExpensesLoaded(expenses)),
    );
  }

  Future<void> _onCreateRecurringExpense(
    CreateRecurringExpenseEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(RecurringExpenseCreating());
    final result = await createRecurringExpense(
      categoryId: event.categoryId,
      title: event.title,
      description: event.description,
      amount: event.amount,
      frequency: event.frequency,
      dayOfMonth: event.dayOfMonth,
      startDate: event.startDate,
      endDate: event.endDate,
    );
    result.fold(
      (failure) => emit(RecurringExpenseCreateError(failure.message)),
      (expense) => emit(RecurringExpenseCreated(expense)),
    );
  }
}
