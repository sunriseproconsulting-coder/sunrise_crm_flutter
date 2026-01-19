import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/finance.dart';
import '../models/finance_model.dart';

abstract class FinanceRemoteDataSource {
  Future<List<SalaryConfigModel>> getSalaryConfigs(FinanceFilter filter);
  Future<SalaryConfigModel> getSalaryConfigById(int id);
  Future<SalaryConfigModel> createSalaryConfig(Map<String, dynamic> data);
  Future<SalaryConfigModel> updateSalaryConfig(int id, Map<String, dynamic> data);
  Future<void> deleteSalaryConfig(int id);
  Future<List<SalaryPaymentModel>> getSalaryPayments(FinanceFilter filter);
  Future<SalaryPaymentModel> getSalaryPaymentById(int id);
  Future<SalaryPaymentModel> createSalaryPayment(Map<String, dynamic> data);
  Future<SalaryPaymentModel> processSalaryPayment(int id, Map<String, dynamic> data);
  Future<void> cancelSalaryPayment(int id);
  Future<List<SalaryPaymentModel>> generateMonthlyPayroll(int month, int year);
  Future<List<ExpenseModel>> getExpenses(FinanceFilter filter);
  Future<ExpenseModel> getExpenseById(int id);
  Future<ExpenseModel> createExpense(Map<String, dynamic> data);
  Future<ExpenseModel> updateExpense(int id, Map<String, dynamic> data);
  Future<void> deleteExpense(int id);
  Future<ExpenseModel> approveExpense(int id, String? remarks);
  Future<ExpenseModel> rejectExpense(int id, String? remarks);
  Future<List<ExpenseCategoryModel>> getExpenseCategories();
  Future<ExpenseCategoryModel> createExpenseCategory(Map<String, dynamic> data);
  Future<void> deleteExpenseCategory(int id);
  Future<List<RecurringExpenseModel>> getRecurringExpenses();
  Future<RecurringExpenseModel> createRecurringExpense(Map<String, dynamic> data);
  Future<RecurringExpenseModel> updateRecurringExpense(int id, Map<String, dynamic> data);
  Future<void> deleteRecurringExpense(int id);
  Future<FinanceSummaryModel> getFinanceSummary(int month, int year);
}

class FinanceRemoteDataSourceImpl implements FinanceRemoteDataSource {
  final Dio dio;

  FinanceRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<SalaryConfigModel>> getSalaryConfigs(FinanceFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.salaryConfigs,
        queryParameters: {
          if (filter.userId != null) 'user_id': filter.userId,
          if (filter.status != null) 'status': filter.status,
          'page': filter.page,
          'per_page': filter.perPage,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => SalaryConfigModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryConfigModel> getSalaryConfigById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.salaryConfigs}/$id');
      if (response.statusCode == 200) {
        return SalaryConfigModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed to get salary config');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryConfigModel> createSalaryConfig(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.salaryConfigs, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return SalaryConfigModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryConfigModel> updateSalaryConfig(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.salaryConfigs}/$id', data: data);
      if (response.statusCode == 200) {
        return SalaryConfigModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteSalaryConfig(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.salaryConfigs}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed to delete salary config');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<SalaryPaymentModel>> getSalaryPayments(FinanceFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.salaryPayments,
        queryParameters: {
          if (filter.userId != null) 'user_id': filter.userId,
          if (filter.month != null) 'month': filter.month,
          if (filter.year != null) 'year': filter.year,
          if (filter.status != null) 'status': filter.status,
          'page': filter.page,
          'per_page': filter.perPage,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => SalaryPaymentModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryPaymentModel> getSalaryPaymentById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.salaryPayments}/$id');
      if (response.statusCode == 200) {
        return SalaryPaymentModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed to get salary payment');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryPaymentModel> createSalaryPayment(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.salaryPayments, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return SalaryPaymentModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed to create salary payment');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<SalaryPaymentModel> processSalaryPayment(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.post('${ApiConstants.salaryPayments}/$id/process', data: data);
      if (response.statusCode == 200) {
        return SalaryPaymentModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> cancelSalaryPayment(int id) async {
    try {
      final response = await dio.post('${ApiConstants.salaryPayments}/$id/cancel');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed to cancel salary payment');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<SalaryPaymentModel>> generateMonthlyPayroll(int month, int year) async {
    try {
      final response = await dio.post(
        '${ApiConstants.salaryPayments}/generate',
        data: {'month': month, 'year': year},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => SalaryPaymentModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<ExpenseModel>> getExpenses(FinanceFilter filter) async {
    try {
      final response = await dio.get(
        ApiConstants.expenses,
        queryParameters: {
          if (filter.categoryId != null) 'category_id': filter.categoryId,
          if (filter.status != null) 'status': filter.status,
          if (filter.startDate != null) 'start_date': filter.startDate!.toIso8601String().split('T')[0],
          if (filter.endDate != null) 'end_date': filter.endDate!.toIso8601String().split('T')[0],
          'page': filter.page,
          'per_page': filter.perPage,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => ExpenseModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseModel> getExpenseById(int id) async {
    try {
      final response = await dio.get('${ApiConstants.expenses}/$id');
      if (response.statusCode == 200) {
        return ExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed to get expense');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseModel> createExpense(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.expenses, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseModel> updateExpense(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.expenses}/$id', data: data);
      if (response.statusCode == 200) {
        return ExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteExpense(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.expenses}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseModel> approveExpense(int id, String? remarks) async {
    try {
      final response = await dio.post(
        '${ApiConstants.expenses}/$id/approve',
        data: {'remarks': remarks},
      );
      if (response.statusCode == 200) {
        return ExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseModel> rejectExpense(int id, String? remarks) async {
    try {
      final response = await dio.post(
        '${ApiConstants.expenses}/$id/reject',
        data: {'remarks': remarks},
      );
      if (response.statusCode == 200) {
        return ExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<ExpenseCategoryModel>> getExpenseCategories() async {
    try {
      final response = await dio.get(ApiConstants.expenseCategories);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => ExpenseCategoryModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<ExpenseCategoryModel> createExpenseCategory(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.expenseCategories, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ExpenseCategoryModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteExpenseCategory(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.expenseCategories}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed to delete expense category');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<List<RecurringExpenseModel>> getRecurringExpenses() async {
    try {
      final response = await dio.get(ApiConstants.recurringExpenses);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? [];
        return data.map((e) => RecurringExpenseModel.fromJson(e)).toList();
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<RecurringExpenseModel> createRecurringExpense(Map<String, dynamic> data) async {
    try {
      final response = await dio.post(ApiConstants.recurringExpenses, data: data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return RecurringExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<RecurringExpenseModel> updateRecurringExpense(int id, Map<String, dynamic> data) async {
    try {
      final response = await dio.put('${ApiConstants.recurringExpenses}/$id', data: data);
      if (response.statusCode == 200) {
        return RecurringExpenseModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<void> deleteRecurringExpense(int id) async {
    try {
      final response = await dio.delete('${ApiConstants.recurringExpenses}/$id');
      if (response.statusCode != 200) {
        throw ServerException(message: response.data['message'] ?? 'Failed to delete recurring expense');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }

  @override
  Future<FinanceSummaryModel> getFinanceSummary(int month, int year) async {
    try {
      final response = await dio.get(
        '${ApiConstants.salaryPayments}/summary',
        queryParameters: {'month': month, 'year': year},
      );
      if (response.statusCode == 200) {
        return FinanceSummaryModel.fromJson(response.data['data']);
      } else {
        throw ServerException(message: response.data['message'] ?? 'Failed');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.response?.data['message'] ?? 'Network error');
    }
  }
}
