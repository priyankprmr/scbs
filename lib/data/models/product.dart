import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final String category;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final String itemType;

  @HiveField(7)
  final String model;

  @HiveField(8)
  final int stockQty;

  @HiveField(9)
  final int lowStockThreshold;

  @HiveField(10)
  final double purchasePrice;

  @HiveField(11)
  final String? size;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.description = '',
    required this.createdAt,
    this.itemType = 'cooler',
    this.model = '',
    this.stockQty = 0,
    this.lowStockThreshold = 0,
    this.purchasePrice = 0,
    this.size,
  });

  factory Product.create({
    required String name,
    double price = 0,
    required String category,
    String description = '',
    String itemType = 'cooler',
    String model = '',
    int stockQty = 0,
    int lowStockThreshold = 0,
    double purchasePrice = 0,
    String? size,
  }) {
    return Product(
      id: const Uuid().v4(),
      name: name,
      price: price,
      category: category,
      description: description,
      createdAt: DateTime.now(),
      itemType: itemType,
      model: model,
      stockQty: stockQty,
      lowStockThreshold: lowStockThreshold,
      purchasePrice: purchasePrice,
      size: size,
    );
  }

  Product copyWith({
    String? name,
    double? price,
    String? category,
    String? description,
    String? itemType,
    String? model,
    int? stockQty,
    int? lowStockThreshold,
    double? purchasePrice,
    String? size,
    bool clearSize = false,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      category: category ?? this.category,
      description: description ?? this.description,
      createdAt: createdAt,
      itemType: itemType ?? this.itemType,
      model: model ?? this.model,
      stockQty: stockQty ?? this.stockQty,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      size: clearSize ? null : (size ?? this.size),
    );
  }

  String get displayName {
    final sizeValue = size?.trim() ?? '';
    return sizeValue.isEmpty ? name : '$sizeValue $name';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    price,
    category,
    description,
    createdAt,
    itemType,
    model,
    stockQty,
    lowStockThreshold,
    purchasePrice,
    size,
  ];
}
