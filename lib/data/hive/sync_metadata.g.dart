// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_metadata.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SyncMetadataAdapter extends TypeAdapter<SyncMetadata> {
  @override
  final int typeId = 10;

  @override
  SyncMetadata read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncMetadata(
      entityType: fields[0] as String,
      serverHash: fields[1] as String?,
      localHash: fields[2] as String?,
      lastSyncAt: fields[3] as DateTime?,
      lastAttemptAt: fields[4] as DateTime?,
      isSyncing: fields[5] as bool,
      cachedCount: fields[6] as int,
      serverCount: fields[7] as int?,
      lastError: fields[8] as String?,
      failureCount: fields[9] as int,
      ttlMinutes: fields[10] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SyncMetadata obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.entityType)
      ..writeByte(1)
      ..write(obj.serverHash)
      ..writeByte(2)
      ..write(obj.localHash)
      ..writeByte(3)
      ..write(obj.lastSyncAt)
      ..writeByte(4)
      ..write(obj.lastAttemptAt)
      ..writeByte(5)
      ..write(obj.isSyncing)
      ..writeByte(6)
      ..write(obj.cachedCount)
      ..writeByte(7)
      ..write(obj.serverCount)
      ..writeByte(8)
      ..write(obj.lastError)
      ..writeByte(9)
      ..write(obj.failureCount)
      ..writeByte(10)
      ..write(obj.ttlMinutes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncMetadataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
