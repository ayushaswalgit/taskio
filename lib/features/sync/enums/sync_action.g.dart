// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_action.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SyncActionAdapter extends TypeAdapter<SyncAction> {
  @override
  final int typeId = 4;

  @override
  SyncAction read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SyncAction.none;
      case 1:
        return SyncAction.create;
      case 2:
        return SyncAction.update;
      case 3:
        return SyncAction.delete;
      default:
        return SyncAction.none;
    }
  }

  @override
  void write(BinaryWriter writer, SyncAction obj) {
    switch (obj) {
      case SyncAction.none:
        writer.writeByte(0);
        break;
      case SyncAction.create:
        writer.writeByte(1);
        break;
      case SyncAction.update:
        writer.writeByte(2);
        break;
      case SyncAction.delete:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncActionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
