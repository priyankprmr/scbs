import '../core/constants/inventory_types.dart';
import '../data/models/order.dart';
import '../data/models/order_item.dart';
import '../data/models/product.dart';
import '../data/models/stock_movement.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/stock_movement_repository.dart';

class InventoryException implements Exception {
  final String message;

  InventoryException(this.message);

  @override
  String toString() => message;
}

class InventoryService {
  final ProductRepository _productRepository;
  final StockMovementRepository _movementRepository;

  InventoryService(this._productRepository, this._movementRepository);

  Future<Product> stockIn(
    String productId,
    int quantity, {
    double unitCost = 0,
    String note = '',
  }) async {
    if (quantity <= 0) {
      throw InventoryException('Stock in quantity must be greater than zero');
    }
    final product = _requireProduct(productId);
    final newStock = product.stockQty + quantity;
    final updated = product.copyWith(
      stockQty: newStock,
      purchasePrice: unitCost > 0 ? unitCost : product.purchasePrice,
    );
    await _productRepository.update(updated);
    await _movementRepository.insert(
      StockMovement.create(
        productId: product.id,
        productName: product.name,
        type: StockMovementType.stockIn,
        delta: quantity,
        unitCost: unitCost,
        note: note,
        stockAfter: newStock,
      ),
    );
    return updated;
  }

  Future<Product> stockOut(
    String productId,
    int quantity, {
    String note = '',
  }) async {
    if (quantity <= 0) {
      throw InventoryException('Stock out quantity must be greater than zero');
    }
    final product = _requireProduct(productId);
    if (quantity > product.stockQty) {
      throw InventoryException(
        'Insufficient stock for ${product.name}. Available: ${product.stockQty}',
      );
    }
    final newStock = product.stockQty - quantity;
    final updated = product.copyWith(stockQty: newStock);
    await _productRepository.update(updated);
    await _movementRepository.insert(
      StockMovement.create(
        productId: product.id,
        productName: product.name,
        type: StockMovementType.stockOut,
        delta: -quantity,
        note: note,
        stockAfter: newStock,
      ),
    );
    return updated;
  }

  Future<Product> adjustStock(
    String productId,
    int newQuantity, {
    String note = '',
  }) async {
    if (newQuantity < 0) {
      throw InventoryException('Stock cannot be negative');
    }
    final product = _requireProduct(productId);
    final delta = newQuantity - product.stockQty;
    if (delta == 0) return product;
    final updated = product.copyWith(stockQty: newQuantity);
    await _productRepository.update(updated);
    await _movementRepository.insert(
      StockMovement.create(
        productId: product.id,
        productName: product.name,
        type: StockMovementType.adjustment,
        delta: delta,
        note: note,
        stockAfter: newQuantity,
      ),
    );
    return updated;
  }

  void validateSale(List<OrderItem> items) {
    final requested = _requestedQuantities(items);
    for (final entry in requested.entries) {
      final product = _productRepository.getById(entry.key);
      if (product == null) {
        throw InventoryException('Product no longer exists for this item');
      }
      if (entry.value > product.stockQty) {
        throw InventoryException(
          'Insufficient stock for ${product.name}. '
          'Available: ${product.stockQty}, requested: ${entry.value}',
        );
      }
    }
  }

  Future<void> applySale(Order order) async {
    validateSale(order.items);
    final requested = _requestedQuantities(order.items);
    final applied = <String, int>{};

    try {
      for (final entry in requested.entries) {
        final product = _requireProduct(entry.key);
        final newStock = product.stockQty - entry.value;
        await _productRepository.update(product.copyWith(stockQty: newStock));
        await _movementRepository.insert(
          StockMovement.create(
            productId: product.id,
            productName: product.name,
            type: StockMovementType.sale,
            delta: -entry.value,
            note: 'Sold via ${order.invoiceNo}',
            orderId: order.id,
            stockAfter: newStock,
          ),
        );
        applied[entry.key] = entry.value;
      }
    } catch (_) {
      for (final entry in applied.entries) {
        final product = _productRepository.getById(entry.key);
        if (product != null) {
          await _productRepository.update(
            product.copyWith(stockQty: product.stockQty + entry.value),
          );
        }
      }
      rethrow;
    }
  }

  Future<void> reverseSale(Order order) async {
    final movements = _movementRepository.getByOrder(order.id);
    final saleMovements = movements
        .where((movement) => movement.type == StockMovementType.sale)
        .toList();
    if (saleMovements.isEmpty) return;

    final alreadyReturned = movements.any(
      (movement) => movement.type == StockMovementType.saleReturn,
    );
    if (alreadyReturned) return;

    for (final movement in saleMovements) {
      final product = _productRepository.getById(movement.productId);
      if (product == null) continue;
      final newStock = product.stockQty - movement.delta;
      await _productRepository.update(product.copyWith(stockQty: newStock));
      await _movementRepository.insert(
        StockMovement.create(
          productId: product.id,
          productName: product.name,
          type: StockMovementType.saleReturn,
          delta: -movement.delta,
          note: 'Order ${order.invoiceNo} deleted',
          orderId: order.id,
          stockAfter: newStock,
        ),
      );
    }
  }

  Future<void> deleteProduct(String productId) async {
    final product = _requireProduct(productId);
    if (product.stockQty != 0) {
      throw InventoryException(
        'Cannot delete ${product.name} while it has stock of ${product.stockQty}',
      );
    }
    final movements = _movementRepository.getByProduct(productId);
    if (movements.isNotEmpty) {
      throw InventoryException(
        'Cannot delete ${product.name} because it has stock history',
      );
    }
    await _productRepository.delete(productId);
  }

  Product _requireProduct(String productId) {
    final product = _productRepository.getById(productId);
    if (product == null) {
      throw InventoryException('Product not found');
    }
    return product;
  }

  Map<String, int> _requestedQuantities(List<OrderItem> items) {
    final requested = <String, int>{};
    for (final item in items) {
      if (item.productId.isEmpty) continue;
      requested[item.productId] =
          (requested[item.productId] ?? 0) + item.quantity;
    }
    return requested;
  }
}
