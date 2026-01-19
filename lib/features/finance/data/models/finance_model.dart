import '../../domain/entities/finance.dart';

class SalaryConfigModel extends SalaryConfig {
  const SalaryConfigModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.paymentType,
    required super.baseSalary,
    super.commissionRate,
    super.targetAmount,
    super.incentiveRate,
    required super.status,
    required super.effectiveFrom,
    super.effectiveTo,
    required super.createdAt,
  });

  factory SalaryConfigModel.fromJson(Map<String, dynamic> json) {
    return SalaryConfigModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? '',
      paymentType: json['payment_type'] ?? 'fixed',
      baseSalary: (json['base_salary'] ?? 0).toDouble(),
      commissionRate: json['commission_rate']?.toDouble(),
      targetAmount: json['target_amount']?.toDouble(),
      incentiveRate: json['incentive_rate']?.toDouble(),
      status: json['status'] ?? 'active',
      effectiveFrom: DateTime.parse(json['effective_from']),
      effectiveTo: json['effective_to'] != null
          ? DateTime.tryParse(json['effective_to'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'payment_type': paymentType,
      'base_salary': baseSalary,
      'commission_rate': commissionRate,
      'target_amount': targetAmount,
      'incentive_rate': incentiveRate,
      'status': status,
      'effective_from': effectiveFrom.toIso8601String().split('T')[0],
      'effective_to': effectiveTo?.toIso8601String().split('T')[0],
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class SalaryPaymentModel extends SalaryPayment {
  const SalaryPaymentModel({
    required super.id,
    required super.userId,
    required super.userName,
    required super.month,
    required super.year,
    required super.baseSalary,
    required super.commission,
    required super.incentive,
    required super.deductions,
    required super.netAmount,
    required super.status,
    super.paymentMode,
    super.transactionRef,
    super.paidAt,
    super.remarks,
    required super.createdAt,
  });

  factory SalaryPaymentModel.fromJson(Map<String, dynamic> json) {
    return SalaryPaymentModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      userName: json['user_name'] ?? '',
      month: json['month'] ?? 1,
      year: json['year'] ?? DateTime.now().year,
      baseSalary: (json['base_salary'] ?? 0).toDouble(),
      commission: (json['commission'] ?? 0).toDouble(),
      incentive: (json['incentive'] ?? 0).toDouble(),
      deductions: (json['deductions'] ?? 0).toDouble(),
      netAmount: (json['net_amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      paymentMode: json['payment_mode'],
      transactionRef: json['transaction_ref'],
      paidAt: json['paid_at'] != null ? DateTime.tryParse(json['paid_at']) : null,
      remarks: json['remarks'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'month': month,
      'year': year,
      'base_salary': baseSalary,
      'commission': commission,
      'incentive': incentive,
      'deductions': deductions,
      'net_amount': netAmount,
      'status': status,
      'payment_mode': paymentMode,
      'transaction_ref': transactionRef,
      'paid_at': paidAt?.toIso8601String(),
      'remarks': remarks,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ExpenseModel extends Expense {
  const ExpenseModel({
    required super.id,
    required super.categoryId,
    required super.categoryName,
    required super.title,
    super.description,
    required super.amount,
    required super.date,
    super.receiptUrl,
    required super.status,
    super.approvedBy,
    super.approverName,
    super.approvedAt,
    super.remarks,
    required super.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      amount: (json['amount'] ?? 0).toDouble(),
      date: DateTime.parse(json['date']),
      receiptUrl: json['receipt_url'],
      status: json['status'] ?? 'pending',
      approvedBy: json['approved_by'],
      approverName: json['approver_name'],
      approvedAt: json['approved_at'] != null
          ? DateTime.tryParse(json['approved_at'])
          : null,
      remarks: json['remarks'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'title': title,
      'description': description,
      'amount': amount,
      'date': date.toIso8601String().split('T')[0],
      'receipt_url': receiptUrl,
      'status': status,
      'approved_by': approvedBy,
      'approver_name': approverName,
      'approved_at': approvedAt?.toIso8601String(),
      'remarks': remarks,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ExpenseCategoryModel extends ExpenseCategory {
  const ExpenseCategoryModel({
    required super.id,
    required super.name,
    super.description,
    super.icon,
    super.isActive,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      icon: json['icon'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'is_active': isActive ? 1 : 0,
    };
  }
}

class RecurringExpenseModel extends RecurringExpense {
  const RecurringExpenseModel({
    required super.id,
    required super.categoryId,
    required super.categoryName,
    required super.title,
    super.description,
    required super.amount,
    required super.frequency,
    required super.dayOfMonth,
    required super.startDate,
    super.endDate,
    required super.isActive,
    super.lastProcessedAt,
    super.nextDueDate,
    required super.createdAt,
  });

  factory RecurringExpenseModel.fromJson(Map<String, dynamic> json) {
    return RecurringExpenseModel(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      amount: (json['amount'] ?? 0).toDouble(),
      frequency: json['frequency'] ?? 'monthly',
      dayOfMonth: json['day_of_month'] ?? 1,
      startDate: DateTime.parse(json['start_date']),
      endDate:
          json['end_date'] != null ? DateTime.tryParse(json['end_date']) : null,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      lastProcessedAt: json['last_processed_at'] != null
          ? DateTime.tryParse(json['last_processed_at'])
          : null,
      nextDueDate: json['next_due_date'] != null
          ? DateTime.tryParse(json['next_due_date'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'title': title,
      'description': description,
      'amount': amount,
      'frequency': frequency,
      'day_of_month': dayOfMonth,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate?.toIso8601String().split('T')[0],
      'is_active': isActive ? 1 : 0,
      'last_processed_at': lastProcessedAt?.toIso8601String(),
      'next_due_date': nextDueDate?.toIso8601String().split('T')[0],
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class FinanceSummaryModel extends FinanceSummary {
  const FinanceSummaryModel({
    required super.totalSalaryPaid,
    required super.totalExpenses,
    required super.pendingSalaries,
    required super.pendingExpenses,
    required super.employeeCount,
    required super.expensesByCategory,
  });

  factory FinanceSummaryModel.fromJson(Map<String, dynamic> json) {
    return FinanceSummaryModel(
      totalSalaryPaid: (json['total_salary_paid'] ?? 0).toDouble(),
      totalExpenses: (json['total_expenses'] ?? 0).toDouble(),
      pendingSalaries: (json['pending_salaries'] ?? 0).toDouble(),
      pendingExpenses: (json['pending_expenses'] ?? 0).toDouble(),
      employeeCount: json['employee_count'] ?? 0,
      expensesByCategory: (json['expenses_by_category'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v ?? 0).toDouble())) ??
          {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_salary_paid': totalSalaryPaid,
      'total_expenses': totalExpenses,
      'pending_salaries': pendingSalaries,
      'pending_expenses': pendingExpenses,
      'employee_count': employeeCount,
      'expenses_by_category': expensesByCategory,
    };
  }
}
