import 'package:equatable/equatable.dart';

class SalaryConfig extends Equatable {
  final int id;
  final int userId;
  final String userName;
  final String paymentType;
  final double baseSalary;
  final double? commissionRate;
  final double? targetAmount;
  final double? incentiveRate;
  final String status;
  final DateTime effectiveFrom;
  final DateTime? effectiveTo;
  final DateTime createdAt;

  const SalaryConfig({
    required this.id,
    required this.userId,
    required this.userName,
    required this.paymentType,
    required this.baseSalary,
    this.commissionRate,
    this.targetAmount,
    this.incentiveRate,
    required this.status,
    required this.effectiveFrom,
    this.effectiveTo,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        paymentType,
        baseSalary,
        commissionRate,
        targetAmount,
        incentiveRate,
        status,
        effectiveFrom,
        effectiveTo,
        createdAt,
      ];
}

class SalaryPayment extends Equatable {
  final int id;
  final int userId;
  final String userName;
  final int month;
  final int year;
  final double baseSalary;
  final double commission;
  final double incentive;
  final double deductions;
  final double netAmount;
  final String status;
  final String? paymentMode;
  final String? transactionRef;
  final DateTime? paidAt;
  final String? remarks;
  final DateTime createdAt;

  const SalaryPayment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.commission,
    required this.incentive,
    required this.deductions,
    required this.netAmount,
    required this.status,
    this.paymentMode,
    this.transactionRef,
    this.paidAt,
    this.remarks,
    required this.createdAt,
  });

  String get monthYearString {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[month - 1]} $year';
  }

  double get grossAmount => baseSalary + commission + incentive;

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        month,
        year,
        baseSalary,
        commission,
        incentive,
        deductions,
        netAmount,
        status,
        paymentMode,
        transactionRef,
        paidAt,
        remarks,
        createdAt,
      ];
}

class Expense extends Equatable {
  final int id;
  final int categoryId;
  final String categoryName;
  final String title;
  final String? description;
  final double amount;
  final DateTime date;
  final String? receiptUrl;
  final String status;
  final int? approvedBy;
  final String? approverName;
  final DateTime? approvedAt;
  final String? remarks;
  final DateTime createdAt;

  const Expense({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    this.description,
    required this.amount,
    required this.date,
    this.receiptUrl,
    required this.status,
    this.approvedBy,
    this.approverName,
    this.approvedAt,
    this.remarks,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        categoryId,
        categoryName,
        title,
        description,
        amount,
        date,
        receiptUrl,
        status,
        approvedBy,
        approverName,
        approvedAt,
        remarks,
        createdAt,
      ];
}

class ExpenseCategory extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? icon;
  final bool isActive;

  const ExpenseCategory({
    required this.id,
    required this.name,
    this.description,
    this.icon,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, description, icon, isActive];
}

class RecurringExpense extends Equatable {
  final int id;
  final int categoryId;
  final String categoryName;
  final String title;
  final String? description;
  final double amount;
  final String frequency;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime? lastProcessedAt;
  final DateTime? nextDueDate;
  final DateTime createdAt;

  const RecurringExpense({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    this.description,
    required this.amount,
    required this.frequency,
    required this.dayOfMonth,
    required this.startDate,
    this.endDate,
    required this.isActive,
    this.lastProcessedAt,
    this.nextDueDate,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        categoryId,
        categoryName,
        title,
        description,
        amount,
        frequency,
        dayOfMonth,
        startDate,
        endDate,
        isActive,
        lastProcessedAt,
        nextDueDate,
        createdAt,
      ];
}

class FinanceSummary extends Equatable {
  final double totalSalaryPaid;
  final double totalExpenses;
  final double pendingSalaries;
  final double pendingExpenses;
  final int employeeCount;
  final Map<String, double> expensesByCategory;

  const FinanceSummary({
    required this.totalSalaryPaid,
    required this.totalExpenses,
    required this.pendingSalaries,
    required this.pendingExpenses,
    required this.employeeCount,
    required this.expensesByCategory,
  });

  @override
  List<Object?> get props => [
        totalSalaryPaid,
        totalExpenses,
        pendingSalaries,
        pendingExpenses,
        employeeCount,
        expensesByCategory,
      ];
}

class FinanceFilter extends Equatable {
  final int? userId;
  final int? month;
  final int? year;
  final String? status;
  final int? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;
  final int page;
  final int perPage;

  const FinanceFilter({
    this.userId,
    this.month,
    this.year,
    this.status,
    this.categoryId,
    this.startDate,
    this.endDate,
    this.page = 1,
    this.perPage = 20,
  });

  FinanceFilter copyWith({
    int? userId,
    int? month,
    int? year,
    String? status,
    int? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    int? page,
    int? perPage,
  }) {
    return FinanceFilter(
      userId: userId ?? this.userId,
      month: month ?? this.month,
      year: year ?? this.year,
      status: status ?? this.status,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        month,
        year,
        status,
        categoryId,
        startDate,
        endDate,
        page,
        perPage,
      ];
}

class PaymentTypes {
  static const String fixed = 'fixed';
  static const String commission = 'commission';
  static const String hybrid = 'hybrid';

  static const List<String> all = [fixed, commission, hybrid];

  static String getDisplayName(String type) {
    switch (type) {
      case fixed:
        return 'Fixed Salary';
      case commission:
        return 'Commission Only';
      case hybrid:
        return 'Fixed + Commission';
      default:
        return type;
    }
  }
}

class PaymentStatus {
  static const String pending = 'pending';
  static const String paid = 'paid';
  static const String cancelled = 'cancelled';

  static const List<String> all = [pending, paid, cancelled];
}

class ExpenseStatus {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';

  static const List<String> all = [pending, approved, rejected];
}
