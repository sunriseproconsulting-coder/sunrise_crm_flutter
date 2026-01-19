// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lead_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LeadHiveModelAdapter extends TypeAdapter<LeadHiveModel> {
  @override
  final int typeId = 1;

  @override
  LeadHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LeadHiveModel(
      id: fields[0] as int,
      name: fields[1] as String,
      phone: fields[2] as String,
      email: fields[3] as String?,
      status: fields[4] as String,
      priority: fields[5] as String,
      source: fields[6] as String,
      requirements: fields[7] as String?,
      notes: fields[8] as String?,
      assignedTo: fields[9] as int?,
      assignedToName: fields[10] as String?,
      isFavorite: fields[11] as bool,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime?,
      lastActivityAt: fields[14] as DateTime?,
      activityCount: fields[15] as int,
      followupCount: fields[16] as int,
      customFieldsJson: fields[17] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, LeadHiveModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.status)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.source)
      ..writeByte(7)
      ..write(obj.requirements)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.assignedTo)
      ..writeByte(10)
      ..write(obj.assignedToName)
      ..writeByte(11)
      ..write(obj.isFavorite)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.lastActivityAt)
      ..writeByte(15)
      ..write(obj.activityCount)
      ..writeByte(16)
      ..write(obj.followupCount)
      ..writeByte(17)
      ..write(obj.customFieldsJson);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LeadHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
