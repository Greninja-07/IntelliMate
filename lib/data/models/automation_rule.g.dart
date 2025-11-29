// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'automation_rule.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AutomationRuleAdapter extends TypeAdapter<AutomationRule> {
  @override
  final int typeId = 2;

  @override
  AutomationRule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AutomationRule(
      id: fields[0] as String?,
      name: fields[1] as String,
      isActive: fields[2] as bool,
      triggerType: fields[3] as TriggerType,
      actionType: fields[4] as ActionType,
      triggerData: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AutomationRule obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isActive)
      ..writeByte(3)
      ..write(obj.triggerType)
      ..writeByte(4)
      ..write(obj.actionType)
      ..writeByte(5)
      ..write(obj.triggerData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AutomationRuleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TriggerTypeAdapter extends TypeAdapter<TriggerType> {
  @override
  final int typeId = 0;

  @override
  TriggerType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TriggerType.time;
      case 1:
        return TriggerType.location;
      case 2:
        return TriggerType.clipboard;
      case 3:
        return TriggerType.voice;
      case 4:
        return TriggerType.battery;
      case 5:
        return TriggerType.wifi;
      default:
        return TriggerType.time;
    }
  }

  @override
  void write(BinaryWriter writer, TriggerType obj) {
    switch (obj) {
      case TriggerType.time:
        writer.writeByte(0);
        break;
      case TriggerType.location:
        writer.writeByte(1);
        break;
      case TriggerType.clipboard:
        writer.writeByte(2);
        break;
      case TriggerType.voice:
        writer.writeByte(3);
        break;
      case TriggerType.battery:
        writer.writeByte(4);
        break;
      case TriggerType.wifi:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TriggerTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ActionTypeAdapter extends TypeAdapter<ActionType> {
  @override
  final int typeId = 1;

  @override
  ActionType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ActionType.notification;
      case 1:
        return ActionType.smartReply;
      case 2:
        return ActionType.classifyText;
      default:
        return ActionType.notification;
    }
  }

  @override
  void write(BinaryWriter writer, ActionType obj) {
    switch (obj) {
      case ActionType.notification:
        writer.writeByte(0);
        break;
      case ActionType.smartReply:
        writer.writeByte(1);
        break;
      case ActionType.classifyText:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
