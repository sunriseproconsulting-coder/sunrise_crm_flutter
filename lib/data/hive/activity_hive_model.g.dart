// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ActivityHiveModelAdapter extends TypeAdapter<ActivityHiveModel> {
  @override
  final int typeId = 2;

  @override
  ActivityHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ActivityHiveModel(
      id: fields[0] as int,
      userId: fields[1] as int,
      userName: fields[2] as String?,
      leadId: fields[3] as int?,
      leadName: fields[4] as String?,
      action: fields[5] as String,
      entityType: fields[6] as String,
      entityId: fields[7] as int?,
      description: fields[8] as String?,
      type: fields[9] as String,
      interactionType: fields[10] as String?,
      additionalDataJson: fields[11] as String?,
      createdAt: fields[12] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ActivityHiveModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.userName)
      ..writeByte(3)
      ..write(obj.leadId)
      ..writeByte(4)
      ..write(obj.leadName)
      ..writeByte(5)
      ..write(obj.action)
      ..writeByte(6)
      ..write(obj.entityType)
      ..writeByte(7)
      ..write(obj.entityId)
      ..writeByte(8)
      ..write(obj.description)
      ..writeByte(9)
      ..write(obj.type)
      ..writeByte(10)
      ..write(obj.interactionType)
      ..writeByte(11)
      ..write(obj.additionalDataJson)
      ..writeByte(12)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FollowupHiveModelAdapter extends TypeAdapter<FollowupHiveModel> {
  @override
  final int typeId = 3;

  @override
  FollowupHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FollowupHiveModel(
      id: fields[0] as int,
      leadId: fields[1] as int,
      leadName: fields[2] as String?,
      userId: fields[3] as int,
      userName: fields[4] as String?,
      scheduledAt: fields[5] as DateTime,
      type: fields[6] as String,
      status: fields[7] as String,
      notes: fields[8] as String?,
      outcome: fields[9] as String?,
      completedAt: fields[10] as DateTime?,
      createdAt: fields[11] as DateTime,
      updatedAt: fields[12] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, FollowupHiveModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.leadId)
      ..writeByte(2)
      ..write(obj.leadName)
      ..writeByte(3)
      ..write(obj.userId)
      ..writeByte(4)
      ..write(obj.userName)
      ..writeByte(5)
      ..write(obj.scheduledAt)
      ..writeByte(6)
      ..write(obj.type)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.outcome)
      ..writeByte(10)
      ..write(obj.completedAt)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FollowupHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DashboardStatsHiveModelAdapter
    extends TypeAdapter<DashboardStatsHiveModel> {
  @override
  final int typeId = 4;

  @override
  DashboardStatsHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DashboardStatsHiveModel(
      totalLeads: fields[0] as int,
      newLeads: fields[1] as int,
      followupsToday: fields[2] as int,
      overdueFollowups: fields[3] as int,
      activitiesThisWeek: fields[4] as int,
      conversionRate: fields[5] as int,
      hotLeads: fields[6] as int,
      warmLeads: fields[7] as int,
      coldLeads: fields[8] as int,
      cachedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DashboardStatsHiveModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.totalLeads)
      ..writeByte(1)
      ..write(obj.newLeads)
      ..writeByte(2)
      ..write(obj.followupsToday)
      ..writeByte(3)
      ..write(obj.overdueFollowups)
      ..writeByte(4)
      ..write(obj.activitiesThisWeek)
      ..writeByte(5)
      ..write(obj.conversionRate)
      ..writeByte(6)
      ..write(obj.hotLeads)
      ..writeByte(7)
      ..write(obj.warmLeads)
      ..writeByte(8)
      ..write(obj.coldLeads)
      ..writeByte(9)
      ..write(obj.cachedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DashboardStatsHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UserHiveModelAdapter extends TypeAdapter<UserHiveModel> {
  @override
  final int typeId = 5;

  @override
  UserHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserHiveModel(
      id: fields[0] as int,
      name: fields[1] as String,
      email: fields[2] as String?,
      phone: fields[3] as String?,
      role: fields[4] as String,
      status: fields[5] as String,
      teamLeadId: fields[6] as int?,
      teamLeadName: fields[7] as String?,
      avatarUrl: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserHiveModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.role)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.teamLeadId)
      ..writeByte(7)
      ..write(obj.teamLeadName)
      ..writeByte(8)
      ..write(obj.avatarUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class NotificationHiveModelAdapter extends TypeAdapter<NotificationHiveModel> {
  @override
  final int typeId = 6;

  @override
  NotificationHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationHiveModel(
      id: fields[0] as int,
      title: fields[1] as String,
      body: fields[2] as String,
      type: fields[3] as String,
      entityType: fields[4] as String?,
      entityId: fields[5] as int?,
      isRead: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      dataJson: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationHiveModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.body)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.entityType)
      ..writeByte(5)
      ..write(obj.entityId)
      ..writeByte(6)
      ..write(obj.isRead)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.dataJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
