import '../../domain/entities/leave.dart';

class LeaveModel extends Leave {
  const LeaveModel({
    required super.id,
    required super.userId,
    super.userName,
    required super.leaveType,
    required super.startDate,
    required super.endDate,
    required super.totalDays,
    required super.reason,
    required super.status,
    super.approvedBy,
    super.approvedByName,
    super.approvedAt,
    super.rejectionReason,
    required super.createdAt,
    super.updatedAt,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    return LeaveModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      userId: json['user_id'] is String ? int.parse(json['user_id']) : json['user_id'],
      userName: json['user_name'] is Map
          ? (json['user_name']['name'] ?? '').toString()
          : json['user_name']?.toString(),
      leaveType: json['leave_type'] is Map
          ? (json['leave_type']['code'] ?? json['leave_type']['name'] ?? 'casual').toString()
          : (json['leave_type'] ?? 'casual').toString(),
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      totalDays: json['total_days'] is String
          ? int.parse(json['total_days'])
          : json['total_days'] ?? 1,
      reason: (json['reason'] ?? '').toString(),
      status: json['status'] is Map
          ? (json['status']['code'] ?? json['status']['name'] ?? 'pending').toString()
          : (json['status'] ?? 'pending').toString(),
      approvedBy: json['approved_by'] != null
          ? (json['approved_by'] is String
              ? int.parse(json['approved_by'])
              : json['approved_by'])
          : null,
      approvedByName: json['approved_by_name'] is Map
          ? (json['approved_by_name']['name'] ?? '').toString()
          : json['approved_by_name']?.toString(),
      approvedAt: json['approved_at'] != null ? DateTime.parse(json['approved_at']) : null,
      rejectionReason: json['rejection_reason']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'leave_type': leaveType,
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
      'total_days': totalDays,
      'reason': reason,
      'status': status,
      'approved_by': approvedBy,
      'approved_by_name': approvedByName,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

class LeaveBalanceModel extends LeaveBalance {
  const LeaveBalanceModel({
    required super.userId,
    required super.leaveType,
    required super.totalAllowed,
    required super.used,
    required super.pending,
    required super.available,
  });

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceModel(
      userId: json['user_id'] is String ? int.parse(json['user_id']) : json['user_id'] ?? 0,
      leaveType: json['leave_type'] is Map
          ? (json['leave_type']['code'] ?? json['leave_type']['name'] ?? 'casual').toString()
          : (json['leave_type'] ?? 'casual').toString(),
      totalAllowed: json['total_allowed'] is String
          ? int.parse(json['total_allowed'])
          : json['total_allowed'] ?? 0,
      used: json['used'] is String ? int.parse(json['used']) : json['used'] ?? 0,
      pending: json['pending'] is String ? int.parse(json['pending']) : json['pending'] ?? 0,
      available: json['available'] is String
          ? int.parse(json['available'])
          : json['available'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'leave_type': leaveType,
      'total_allowed': totalAllowed,
      'used': used,
      'pending': pending,
      'available': available,
    };
  }
}

class LeaveTypeModel extends LeaveType {
  const LeaveTypeModel({
    required super.id,
    required super.name,
    required super.code,
    required super.defaultDays,
    super.isPaid,
    super.isCarryForward,
    super.description,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      defaultDays: json['default_days'] is String
          ? int.parse(json['default_days'])
          : json['default_days'] ?? 0,
      isPaid: json['is_paid'] == true || json['is_paid'] == 1,
      isCarryForward: json['is_carry_forward'] == true || json['is_carry_forward'] == 1,
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'default_days': defaultDays,
      'is_paid': isPaid,
      'is_carry_forward': isCarryForward,
      'description': description,
    };
  }
}
