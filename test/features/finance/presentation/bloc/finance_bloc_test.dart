import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/finance/domain/entities/finance.dart';
import 'package:sunrise_crm/features/finance/domain/usecases/finance_usecases.dart';
import 'package:sunrise_crm/features/finance/presentation/bloc/finance_bloc.dart';
import 'package:sunrise_crm/features/finance/presentation/bloc/finance_event.dart';
import 'package:sunrise_crm/features/finance/presentation/bloc/finance_state.dart';

class MockGetFinanceSummary extends Mock implements GetFinanceSummary {}
class MockGetSalaryConfigs extends Mock implements GetSalaryConfigs {}
class MockCreateSalaryConfig extends Mock implements CreateSalaryConfig {}
class MockGetSalaryPayments extends Mock implements GetSalaryPayments {}
class MockProcessSalaryPayment extends Mock implements ProcessSalaryPayment {}
class MockGenerateMonthlyPayroll extends Mock implements GenerateMonthlyPayroll {}
class MockGetExpenses extends Mock implements GetExpenses {}
class MockCreateExpense extends Mock implements CreateExpense {}
class MockApproveExpense extends Mock implements ApproveExpense {}
class MockRejectExpense extends Mock implements RejectExpense {}
class MockDeleteExpense extends Mock implements DeleteExpense {}
class MockGetExpenseCategories extends Mock implements GetExpenseCategories {}
class MockGetRecurringExpenses extends Mock implements GetRecurringExpenses {}
class MockCreateRecurringExpense extends Mock implements CreateRecurringExpense {}

void main() {
  late FinanceBloc bloc;
  late MockGetFinanceSummary mockGetFinanceSummary;
  late MockGetSalaryConfigs mockGetSalaryConfigs;
  late MockCreateSalaryConfig mockCreateSalaryConfig;
  late MockGetSalaryPayments mockGetSalaryPayments;
  late MockProcessSalaryPayment mockProcessSalaryPayment;
  late MockGenerateMonthlyPayroll mockGenerateMonthlyPayroll;
  late MockGetExpenses mockGetExpenses;
  late MockCreateExpense mockCreateExpense;
  late MockApproveExpense mockApproveExpense;
  late MockRejectExpense mockRejectExpense;
  late MockDeleteExpense mockDeleteExpense;
  late MockGetExpenseCategories mockGetExpenseCategories;
  late MockGetRecurringExpenses mockGetRecurringExpenses;
  late MockCreateRecurringExpense mockCreateRecurringExpense;

  setUp(() {
    mockGetFinanceSummary = MockGetFinanceSummary();
    mockGetSalaryConfigs = MockGetSalaryConfigs();
    mockCreateSalaryConfig = MockCreateSalaryConfig();
    mockGetSalaryPayments = MockGetSalaryPayments();
    mockProcessSalaryPayment = MockProcessSalaryPayment();
    mockGenerateMonthlyPayroll = MockGenerateMonthlyPayroll();
    mockGetExpenses = MockGetExpenses();
    mockCreateExpense = MockCreateExpense();
    mockApproveExpense = MockApproveExpense();
    mockRejectExpense = MockRejectExpense();
    mockDeleteExpense = MockDeleteExpense();
    mockGetExpenseCategories = MockGetExpenseCategories();
    mockGetRecurringExpenses = MockGetRecurringExpenses();
    mockCreateRecurringExpense = MockCreateRecurringExpense();

    bloc = FinanceBloc(
      getFinanceSummary: mockGetFinanceSummary,
      getSalaryConfigs: mockGetSalaryConfigs,
      createSalaryConfig: mockCreateSalaryConfig,
      getSalaryPayments: mockGetSalaryPayments,
      processSalaryPayment: mockProcessSalaryPayment,
      generateMonthlyPayroll: mockGenerateMonthlyPayroll,
      getExpenses: mockGetExpenses,
      createExpense: mockCreateExpense,
      approveExpense: mockApproveExpense,
      rejectExpense: mockRejectExpense,
      deleteExpense: mockDeleteExpense,
      getExpenseCategories: mockGetExpenseCategories,
      getRecurringExpenses: mockGetRecurringExpenses,
      createRecurringExpense: mockCreateRecurringExpense,
    );
  });

  tearDown(() {
    bloc.close();
  });

  // Test Data
  final tFinanceSummary = FinanceSummary(
    totalSalaryPaid: 100000,
    totalExpenses: 50000,
    pendingSalaries: 25000,
    pendingExpenses: 10000,
    employeeCount: 10,
    expensesByCategory: {'Office': 20000, 'Travel': 30000},
  );

  final tSalaryConfig = SalaryConfig(
    id: 1,
    userId: 1,
    userName: 'John Doe',
    paymentType: 'fixed',
    baseSalary: 50000,
    status: 'active',
    effectiveFrom: DateTime(2024, 1, 1),
    createdAt: DateTime(2024, 1, 1),
  );

  final tSalaryPayment = SalaryPayment(
    id: 1,
    userId: 1,
    userName: 'John Doe',
    month: 1,
    year: 2024,
    baseSalary: 50000,
    commission: 5000,
    incentive: 2000,
    deductions: 1000,
    netAmount: 56000,
    status: 'pending',
    createdAt: DateTime(2024, 1, 1),
  );

  final tExpense = Expense(
    id: 1,
    categoryId: 1,
    categoryName: 'Office',
    title: 'Office Supplies',
    amount: 5000,
    date: DateTime(2024, 1, 15),
    status: 'pending',
    createdAt: DateTime(2024, 1, 15),
  );

  final tExpenseCategory = ExpenseCategory(
    id: 1,
    name: 'Office',
    description: 'Office expenses',
    isActive: true,
  );

  final tRecurringExpense = RecurringExpense(
    id: 1,
    categoryId: 1,
    categoryName: 'Utilities',
    title: 'Internet Bill',
    amount: 2000,
    frequency: 'monthly',
    dayOfMonth: 1,
    startDate: DateTime(2024, 1, 1),
    isActive: true,
    createdAt: DateTime(2024, 1, 1),
  );

  const tFilter = FinanceFilter();

  group('LoadFinanceSummary', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [FinanceSummaryLoading, FinanceSummaryLoaded] when successful',
      build: () {
        when(() => mockGetFinanceSummary(any(), any()))
            .thenAnswer((_) async => Right(tFinanceSummary));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFinanceSummary(month: 1, year: 2024)),
      expect: () => [
        FinanceSummaryLoading(),
        FinanceSummaryLoaded(tFinanceSummary),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [FinanceSummaryLoading, FinanceSummaryError] when fails',
      build: () {
        when(() => mockGetFinanceSummary(any(), any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFinanceSummary(month: 1, year: 2024)),
      expect: () => [
        FinanceSummaryLoading(),
        const FinanceSummaryError('Error'),
      ],
    );
  });

  group('LoadSalaryConfigs', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryConfigsLoading, SalaryConfigsLoaded] when successful',
      build: () {
        when(() => mockGetSalaryConfigs(any()))
            .thenAnswer((_) async => Right([tSalaryConfig]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSalaryConfigs()),
      expect: () => [
        SalaryConfigsLoading(),
        SalaryConfigsLoaded([tSalaryConfig], tFilter),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryConfigsLoading, SalaryConfigsError] when fails',
      build: () {
        when(() => mockGetSalaryConfigs(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSalaryConfigs()),
      expect: () => [
        SalaryConfigsLoading(),
        const SalaryConfigsError('Error'),
      ],
    );
  });

  group('CreateSalaryConfigEvent', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryConfigCreating, SalaryConfigCreated] when successful',
      build: () {
        when(() => mockCreateSalaryConfig(
              userId: any(named: 'userId'),
              paymentType: any(named: 'paymentType'),
              baseSalary: any(named: 'baseSalary'),
              commissionRate: any(named: 'commissionRate'),
              targetAmount: any(named: 'targetAmount'),
              incentiveRate: any(named: 'incentiveRate'),
              effectiveFrom: any(named: 'effectiveFrom'),
            )).thenAnswer((_) async => Right(tSalaryConfig));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateSalaryConfigEvent(
        userId: 1,
        paymentType: 'fixed',
        baseSalary: 50000,
        effectiveFrom: DateTime(2024, 1, 1),
      )),
      expect: () => [
        SalaryConfigCreating(),
        SalaryConfigCreated(tSalaryConfig),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryConfigCreating, SalaryConfigCreateError] when fails',
      build: () {
        when(() => mockCreateSalaryConfig(
              userId: any(named: 'userId'),
              paymentType: any(named: 'paymentType'),
              baseSalary: any(named: 'baseSalary'),
              commissionRate: any(named: 'commissionRate'),
              targetAmount: any(named: 'targetAmount'),
              incentiveRate: any(named: 'incentiveRate'),
              effectiveFrom: any(named: 'effectiveFrom'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateSalaryConfigEvent(
        userId: 1,
        paymentType: 'fixed',
        baseSalary: 50000,
        effectiveFrom: DateTime(2024, 1, 1),
      )),
      expect: () => [
        SalaryConfigCreating(),
        const SalaryConfigCreateError('Error'),
      ],
    );
  });

  group('LoadSalaryPayments', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryPaymentsLoading, SalaryPaymentsLoaded] when successful',
      build: () {
        when(() => mockGetSalaryPayments(any()))
            .thenAnswer((_) async => Right([tSalaryPayment]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSalaryPayments()),
      expect: () => [
        SalaryPaymentsLoading(),
        SalaryPaymentsLoaded([tSalaryPayment], tFilter),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryPaymentsLoading, SalaryPaymentsError] when fails',
      build: () {
        when(() => mockGetSalaryPayments(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSalaryPayments()),
      expect: () => [
        SalaryPaymentsLoading(),
        const SalaryPaymentsError('Error'),
      ],
    );
  });

  group('ProcessSalaryPaymentEvent', () {
    final tProcessedPayment = SalaryPayment(
      id: 1,
      userId: 1,
      userName: 'John Doe',
      month: 1,
      year: 2024,
      baseSalary: 50000,
      commission: 5000,
      incentive: 2000,
      deductions: 1000,
      netAmount: 56000,
      status: 'paid',
      paymentMode: 'bank_transfer',
      paidAt: DateTime(2024, 1, 31),
      createdAt: DateTime(2024, 1, 1),
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryPaymentProcessing, SalaryPaymentProcessed] when successful',
      build: () {
        when(() => mockProcessSalaryPayment(
              id: any(named: 'id'),
              paymentMode: any(named: 'paymentMode'),
              transactionRef: any(named: 'transactionRef'),
              remarks: any(named: 'remarks'),
            )).thenAnswer((_) async => Right(tProcessedPayment));
        return bloc;
      },
      act: (bloc) => bloc.add(const ProcessSalaryPaymentEvent(
        paymentId: 1,
        paymentMode: 'bank_transfer',
      )),
      expect: () => [
        SalaryPaymentProcessing(),
        SalaryPaymentProcessed(tProcessedPayment),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [SalaryPaymentProcessing, SalaryPaymentProcessError] when fails',
      build: () {
        when(() => mockProcessSalaryPayment(
              id: any(named: 'id'),
              paymentMode: any(named: 'paymentMode'),
              transactionRef: any(named: 'transactionRef'),
              remarks: any(named: 'remarks'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ProcessSalaryPaymentEvent(
        paymentId: 1,
        paymentMode: 'bank_transfer',
      )),
      expect: () => [
        SalaryPaymentProcessing(),
        const SalaryPaymentProcessError('Error'),
      ],
    );
  });

  group('GeneratePayrollEvent', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [PayrollGenerating, PayrollGenerated] when successful',
      build: () {
        when(() => mockGenerateMonthlyPayroll(any(), any()))
            .thenAnswer((_) async => Right([tSalaryPayment]));
        return bloc;
      },
      act: (bloc) => bloc.add(const GeneratePayrollEvent(month: 1, year: 2024)),
      expect: () => [
        PayrollGenerating(),
        PayrollGenerated([tSalaryPayment]),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [PayrollGenerating, PayrollGenerateError] when fails',
      build: () {
        when(() => mockGenerateMonthlyPayroll(any(), any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const GeneratePayrollEvent(month: 1, year: 2024)),
      expect: () => [
        PayrollGenerating(),
        const PayrollGenerateError('Error'),
      ],
    );
  });

  group('LoadExpenses', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpensesLoading, ExpensesLoaded] when successful',
      build: () {
        when(() => mockGetExpenses(any()))
            .thenAnswer((_) async => Right([tExpense]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadExpenses()),
      expect: () => [
        ExpensesLoading(),
        ExpensesLoaded([tExpense], tFilter),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpensesLoading, ExpensesError] when fails',
      build: () {
        when(() => mockGetExpenses(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadExpenses()),
      expect: () => [
        ExpensesLoading(),
        const ExpensesError('Error'),
      ],
    );
  });

  group('CreateExpenseEvent', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseCreating, ExpenseCreated] when successful',
      build: () {
        when(() => mockCreateExpense(
              categoryId: any(named: 'categoryId'),
              title: any(named: 'title'),
              description: any(named: 'description'),
              amount: any(named: 'amount'),
              date: any(named: 'date'),
              receiptUrl: any(named: 'receiptUrl'),
            )).thenAnswer((_) async => Right(tExpense));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateExpenseEvent(
        categoryId: 1,
        title: 'Office Supplies',
        amount: 5000,
        date: DateTime(2024, 1, 15),
      )),
      expect: () => [
        ExpenseCreating(),
        ExpenseCreated(tExpense),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseCreating, ExpenseCreateError] when fails',
      build: () {
        when(() => mockCreateExpense(
              categoryId: any(named: 'categoryId'),
              title: any(named: 'title'),
              description: any(named: 'description'),
              amount: any(named: 'amount'),
              date: any(named: 'date'),
              receiptUrl: any(named: 'receiptUrl'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateExpenseEvent(
        categoryId: 1,
        title: 'Office Supplies',
        amount: 5000,
        date: DateTime(2024, 1, 15),
      )),
      expect: () => [
        ExpenseCreating(),
        const ExpenseCreateError('Error'),
      ],
    );
  });

  group('ApproveExpenseEvent', () {
    final tApprovedExpense = Expense(
      id: 1,
      categoryId: 1,
      categoryName: 'Office',
      title: 'Office Supplies',
      amount: 5000,
      date: DateTime(2024, 1, 15),
      status: 'approved',
      approvedBy: 1,
      approverName: 'Admin',
      approvedAt: DateTime(2024, 1, 16),
      createdAt: DateTime(2024, 1, 15),
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseApproving, ExpenseApproved] when successful',
      build: () {
        when(() => mockApproveExpense(any(), any()))
            .thenAnswer((_) async => Right(tApprovedExpense));
        return bloc;
      },
      act: (bloc) => bloc.add(const ApproveExpenseEvent(1)),
      expect: () => [
        ExpenseApproving(),
        ExpenseApproved(tApprovedExpense),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseApproving, ExpenseApproveError] when fails',
      build: () {
        when(() => mockApproveExpense(any(), any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ApproveExpenseEvent(1)),
      expect: () => [
        ExpenseApproving(),
        const ExpenseApproveError('Error'),
      ],
    );
  });

  group('RejectExpenseEvent', () {
    final tRejectedExpense = Expense(
      id: 1,
      categoryId: 1,
      categoryName: 'Office',
      title: 'Office Supplies',
      amount: 5000,
      date: DateTime(2024, 1, 15),
      status: 'rejected',
      approvedBy: 1,
      approverName: 'Admin',
      approvedAt: DateTime(2024, 1, 16),
      remarks: 'Not approved',
      createdAt: DateTime(2024, 1, 15),
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseRejecting, ExpenseRejected] when successful',
      build: () {
        when(() => mockRejectExpense(any(), any()))
            .thenAnswer((_) async => Right(tRejectedExpense));
        return bloc;
      },
      act: (bloc) => bloc.add(const RejectExpenseEvent(1, 'Not approved')),
      expect: () => [
        ExpenseRejecting(),
        ExpenseRejected(tRejectedExpense),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseRejecting, ExpenseRejectError] when fails',
      build: () {
        when(() => mockRejectExpense(any(), any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const RejectExpenseEvent(1, 'Not approved')),
      expect: () => [
        ExpenseRejecting(),
        const ExpenseRejectError('Error'),
      ],
    );
  });

  group('DeleteExpenseEvent', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseDeleting, ExpenseDeleted] when successful',
      build: () {
        when(() => mockDeleteExpense(any()))
            .thenAnswer((_) async => const Right(null));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteExpenseEvent(1)),
      expect: () => [
        ExpenseDeleting(),
        const ExpenseDeleted(1),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseDeleting, ExpenseDeleteError] when fails',
      build: () {
        when(() => mockDeleteExpense(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteExpenseEvent(1)),
      expect: () => [
        ExpenseDeleting(),
        const ExpenseDeleteError('Error'),
      ],
    );
  });

  group('LoadExpenseCategories', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseCategoriesLoading, ExpenseCategoriesLoaded] when successful',
      build: () {
        when(() => mockGetExpenseCategories())
            .thenAnswer((_) async => Right([tExpenseCategory]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadExpenseCategories()),
      expect: () => [
        ExpenseCategoriesLoading(),
        ExpenseCategoriesLoaded([tExpenseCategory]),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [ExpenseCategoriesLoading, ExpenseCategoriesError] when fails',
      build: () {
        when(() => mockGetExpenseCategories())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadExpenseCategories()),
      expect: () => [
        ExpenseCategoriesLoading(),
        const ExpenseCategoriesError('Error'),
      ],
    );
  });

  group('LoadRecurringExpenses', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [RecurringExpensesLoading, RecurringExpensesLoaded] when successful',
      build: () {
        when(() => mockGetRecurringExpenses())
            .thenAnswer((_) async => Right([tRecurringExpense]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadRecurringExpenses()),
      expect: () => [
        RecurringExpensesLoading(),
        RecurringExpensesLoaded([tRecurringExpense]),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [RecurringExpensesLoading, RecurringExpensesError] when fails',
      build: () {
        when(() => mockGetRecurringExpenses())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadRecurringExpenses()),
      expect: () => [
        RecurringExpensesLoading(),
        const RecurringExpensesError('Error'),
      ],
    );
  });

  group('CreateRecurringExpenseEvent', () {
    blocTest<FinanceBloc, FinanceState>(
      'emits [RecurringExpenseCreating, RecurringExpenseCreated] when successful',
      build: () {
        when(() => mockCreateRecurringExpense(
              categoryId: any(named: 'categoryId'),
              title: any(named: 'title'),
              description: any(named: 'description'),
              amount: any(named: 'amount'),
              frequency: any(named: 'frequency'),
              dayOfMonth: any(named: 'dayOfMonth'),
              startDate: any(named: 'startDate'),
              endDate: any(named: 'endDate'),
            )).thenAnswer((_) async => Right(tRecurringExpense));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateRecurringExpenseEvent(
        categoryId: 1,
        title: 'Internet Bill',
        amount: 2000,
        frequency: 'monthly',
        dayOfMonth: 1,
        startDate: DateTime(2024, 1, 1),
      )),
      expect: () => [
        RecurringExpenseCreating(),
        RecurringExpenseCreated(tRecurringExpense),
      ],
    );

    blocTest<FinanceBloc, FinanceState>(
      'emits [RecurringExpenseCreating, RecurringExpenseCreateError] when fails',
      build: () {
        when(() => mockCreateRecurringExpense(
              categoryId: any(named: 'categoryId'),
              title: any(named: 'title'),
              description: any(named: 'description'),
              amount: any(named: 'amount'),
              frequency: any(named: 'frequency'),
              dayOfMonth: any(named: 'dayOfMonth'),
              startDate: any(named: 'startDate'),
              endDate: any(named: 'endDate'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(CreateRecurringExpenseEvent(
        categoryId: 1,
        title: 'Internet Bill',
        amount: 2000,
        frequency: 'monthly',
        dayOfMonth: 1,
        startDate: DateTime(2024, 1, 1),
      )),
      expect: () => [
        RecurringExpenseCreating(),
        const RecurringExpenseCreateError('Error'),
      ],
    );
  });
}
