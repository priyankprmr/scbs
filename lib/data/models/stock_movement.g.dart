// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_movement.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StockMovementAdapter extends TypeAdapter<StockMovement> {
  @override
  final typeId = 5;

  @override
  StockMovement read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockMovement(
      id: fields[0] as String,
      productId: fields[1] as String,
      productName: fields[2] as String,
      type: fields[3] as String,
      delta: (fields[4] as num).toInt(),
      unitCost: fields[5] == null ? 0 : (fields[5] as num).toDouble(),
      note: fields[6] == null ? '' : fields[6] as String,
      orderId: fields[7] == null ? '' : fields[7] as String,
      date: fields[8] as DateTime,
      stockAfter: (fields[9] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, StockMovement obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.delta)
      ..writeByte(5)
      ..write(obj.unitCost)
      ..writeByte(6)
      ..write(obj.note)
      ..writeByte(7)
      ..write(obj.orderId)
      ..writeByte(8)
      ..write(obj.date)
      ..writeByte(9)
      ..write(obj.stockAfter);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockMovementAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
