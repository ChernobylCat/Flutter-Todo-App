// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TodoModelAdapter extends TypeAdapter<TodoModel> {
  @override
  final int typeId = 0;

  @override
  TodoModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TodoModel(
      id: fields[0] as String,
      title: fields[1] as String,
      createdAt: fields[7] as DateTime,
      description: fields[2] as String,
      isCompleted: fields[3] as bool,
      category: fields[4] as String?,
      priority: fields[5] as PriorityModel,
      dueDate: fields[6] as DateTime?,
      updatedAt: fields[8] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TodoModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PriorityModelAdapter extends TypeAdapter<PriorityModel> {
  @override
  final int typeId = 1;

  @override
  PriorityModel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PriorityModel.low;
      case 1:
        return PriorityModel.medium;
      case 2:
        return PriorityModel.high;
      default:
        return PriorityModel.low;
    }
  }

  @override
  void write(BinaryWriter writer, PriorityModel obj) {
    switch (obj) {
      case PriorityModel.low:
        writer.writeByte(0);
        break;
      case PriorityModel.medium:
        writer.writeByte(1);
        break;
      case PriorityModel.high:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriorityModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
