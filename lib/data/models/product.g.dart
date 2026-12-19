// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final typeId = 1;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as String,
      name: fields[1] as String,
      price: (fields[2] as num).toDouble(),
      category: fields[3] as String,
      description: fields[4] == null ? '' : fields[4] as String,
      createdAt: fields[5] as DateTime,
      itemType: fields[6] == null ? 'cooler' : fields[6] as String,
      model: fields[7] == null ? '' : fields[7] as String,
      stockQty: fields[8] == null ? 0 : (fields[8] as num).toInt(),
      lowStockThreshold: fields[9] == null ? 0 : (fields[9] as num).toInt(),
      purchasePrice: fields[10] == null ? 0 : (fields[10] as num).toDouble(),
      size: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.price)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.itemType)
      ..writeByte(7)
      ..write(obj.model)
      ..writeByte(8)
      ..write(obj.stockQty)
      ..writeByte(9)
      ..write(obj.lowStockThreshold)
      ..writeByte(10)
      ..write(obj.purchasePrice)
      ..writeByte(11)
      ..write(obj.size);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
