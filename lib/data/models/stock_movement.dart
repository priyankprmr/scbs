import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

part 'stock_movement.g.dart';

@HiveType(typeId: 5)
class StockMovement extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String productId;

  @HiveField(2)
  final String productName;

  @HiveField(3)
  final String type;

  @HiveField(4)
  final int delta;

  @HiveField(5)
  final double unitCost;

  @HiveField(6)
  final String note;

  @HiveField(7)
  final String orderId;

  @HiveField(8)
  final DateTime date;

  @HiveField(9)
  final int stockAfter;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.delta,
    this.unitCost = 0,
    this.note = '',
    this.orderId = '',
    required this.date,
    required this.stockAfter,
  });

  factory StockMovement.create({
    required String productId,
    required String productName,
    required String type,
    required int delta,
    double unitCost = 0,
    String note = '',
    String orderId = '',
    required int stockAfter,
  }) {
    return StockMovement(
      id: const Uuid().v4(),
      productId: productId,
      productName: productName,
      type: type,
      delta: delta,
      unitCost: unitCost,
      note: note,
      orderId: orderId,
      date: DateTime.now(),
      stockAfter: stockAfter,
    );
  }

  bool get isIncoming => delta > 0;

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    type,
    delta,
    unitCost,
    note,
    orderId,
    date,
    stockAfter,
  ];
}
