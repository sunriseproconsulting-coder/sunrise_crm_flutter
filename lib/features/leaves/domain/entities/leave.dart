import 'package:equatable/equatable.dart';

/// Leave entity
class Leave extends Equatable {
  final int id;
  final int userId;
  final String? userName;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final String reason;
  final String status; // pending, approved, rejected, cancelled
  final int? approvedBy;
  final String? approvedByName;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Leave({
    required this.id,
    required this.userId,
    this.userName,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.approvedByName,
    this.approvedAt,
    this.rejectionReason,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  Leave copyWith({
    int? id,
    int? userId,
    String? userName,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    int? totalDays,
    String? reason,
    String? status,
    int? approvedBy,
    String? approvedByName,
    DateTime? approvedAt,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Leave(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedByName: approvedByName ?? this.approvedByName,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        leaveType,
        startDate,
        endDate,
        totalDays,
        reason,
        status,
        approvedBy,
        approvedByName,
        approvedAt,
        rejectionReason,
        createdAt,
        updatedAt,
      ];
}

/// Leave Balance entity
class LeaveBalance extends Equatable {
  final int userId;
  final String leaveType;
  final int totalAllowed;
  final int used;
  final int pending;
  final int available;

  const LeaveBalance({
    required this.userId,
    required this.leaveType,
    required this.totalAllowed,
    required this.used,
    required this.pending,
    required this.available,
  });

  LeaveBalance copyWith({
    int? userId,
    String? leaveType,
    int? totalAllowed,
    int? used,
    int? pending,
    int? available,
  }) {
    return LeaveBalance(
      userId: userId ?? this.userId,
      leaveType: leaveType ?? this.leaveType,
      totalAllowed: totalAllowed ?? this.totalAllowed,
      used: used ?? this.used,
      pending: pending ?? this.pending,
      available: available ?? this.available,
    );
  }

  @override
  List<Object?> get props => [userId, leaveType, totalAllowed, used, pending, available];
}

/// Leave Type entity
class LeaveType extends Equatable {
  final int id;
  final String name;
  final String code;
  final int defaultDays;
  final bool isPaid;
  final bool isCarryForward;
  final String? description;

  const LeaveType({
    required this.id,
    required this.name,
    required this.code,
    required this.defaultDays,
    this.isPaid = true,
    this.isCarryForward = false,
    this.description,
  });

  @override
  List<Object?> get props => [id, name, code, defaultDays, isPaid, isCarryForward, description];
}

/// Leave status constants
class LeaveStatus {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
  static const String cancelled = 'cancelled';

  static const List<String> values = [pending, approved, rejected, cancelled];
}

/// Common leave types
class LeaveTypes {
  static const String casual = 'casual';
  static const String sick = 'sick';
  static const String earned = 'earned';
  static const String unpaid = 'unpaid';
  static const String maternity = 'maternity';
  static const String paternity = 'paternity';
  static const String compensatory = 'compensatory';

  static const List<String> values = [
    casual,
    sick,
    earned,
    unpaid,
    maternity,
    paternity,
    compensatory,
  ];

  static String getDisplayName(String type) {
    switch (type) {
      case casual:
        return 'Casual Leave';
      case sick:
        return 'Sick Leave';
      case earned:
        return 'Earned Leave';
      case unpaid:
        return 'Unpaid Leave';
      case maternity:
        return 'Maternity Leave';
      case paternity:
        return 'Paternity Leave';
      case compensatory:
        return 'Compensatory Off';
      default:
        return type.toUpperCase();
    }
  }
}

/// Leave filter for list queries
class LeaveFilter extends Equatable {
  final String? status;
  final String? leaveType;
  final int? userId;
  final DateTime? fromDate;
  final DateTime? toDate;

  const LeaveFilter({
    this.status,
    this.leaveType,
    this.userId,
    this.fromDate,
    this.toDate,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    if (leaveType != null) params['leave_type'] = leaveType;
    if (userId != null) params['user_id'] = userId;
    if (fromDate != null) params['from_date'] = fromDate!.toIso8601String().split('T')[0];
    if (toDate != null) params['to_date'] = toDate!.toIso8601String().split('T')[0];
    return params;
  }

  @override
  List<Object?> get props => [status, leaveType, userId, fromDate, toDate];
}
