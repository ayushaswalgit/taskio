// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskHiveModelAdapter extends TypeAdapter<TaskHiveModel> {
  @override
  final int typeId = 3;

  @override
  TaskHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskHiveModel(
      id: fields[0] as int,
      title: fields[1] as String,
      description: fields[2] as String,
      goalId: fields[3] as int?,
      isCompleted: fields[4] as bool,
      priorityId: fields[5] as int?,
      statusId: fields[6] as int?,
      priorityName: fields[7] as String?,
      statusName: fields[8] as String?,
      goalName: fields[9] as String?,
      dueDate: fields[10] as DateTime?,
      serverId: fields[11] as int?,
      clientUuid: fields[12] as String?,
      syncStatus: fields[13] as String?,
      isDeleted: fields[14] as bool,
      deletedAt: fields[15] as DateTime?,
      syncAction: fields[16] as SyncAction?,
      notificationId: fields[17] as int?,
      recurrenceType: fields[18] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TaskHiveModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.goalId)
      ..writeByte(4)
      ..write(obj.isCompleted)
      ..writeByte(5)
      ..write(obj.priorityId)
      ..writeByte(6)
      ..write(obj.statusId)
      ..writeByte(7)
      ..write(obj.priorityName)
      ..writeByte(8)
      ..write(obj.statusName)
      ..writeByte(9)
      ..write(obj.goalName)
      ..writeByte(10)
      ..write(obj.dueDate)
      ..writeByte(11)
      ..write(obj.serverId)
      ..writeByte(12)
      ..write(obj.clientUuid)
      ..writeByte(13)
      ..write(obj.syncStatus)
      ..writeByte(14)
      ..write(obj.isDeleted)
      ..writeByte(15)
      ..write(obj.deletedAt)
      ..writeByte(16)
      ..write(obj.syncAction)
      ..writeByte(17)
      ..write(obj.notificationId)
      ..writeByte(18)
      ..write(obj.recurrenceType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
