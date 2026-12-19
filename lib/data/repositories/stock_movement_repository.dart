import 'package:hive_ce/hive.dart';

import '../models/stock_movement.dart';

class StockMovementRepository {
  final Box<StockMovement> _box;

  StockMovementRepository(this._box);

  List<StockMovement> getAll() {
    final movements = _box.values.toList();
    movements.sort((a, b) => b.date.compareTo(a.date));
    return movements;
  }

  List<StockMovement> getByProduct(String productId) {
    final movements = _box.values
        .where((movement) => movement.productId == productId)
        .toList();
    movements.sort((a, b) => b.date.compareTo(a.date));
    return movements;
  }

  List<StockMovement> getByOrder(String orderId) {
    return _box.values
        .where((movement) => movement.orderId == orderId)
        .toList();
  }

  Future<void> insert(StockMovement movement) =>
      _box.put(movement.id, movement);

  Future<void> clear() => _box.clear();
}
