import 'package:equatable/equatable.dart';

import '../../../core/constants/inventory_types.dart';
import '../../../data/models/product.dart';

sealed class InventoryState extends Equatable {
  const InventoryState();

  @override
  List<Object?> get props => [];
}

final class InventoryInitial extends InventoryState {
  const InventoryInitial();
}

final class InventoryLoading extends InventoryState {
  const InventoryLoading();
}

final class InventoryLoaded extends InventoryState {
  final List<Product> products;
  final List<Product> allProducts;
  final ItemType? filterType;
  final bool lowStockOnly;
  final String query;

  const InventoryLoaded({
    required this.products,
    required this.allProducts,
    this.filterType,
    this.lowStockOnly = false,
    this.query = '',
  });

  @override
  List<Object?> get props => [
    products,
    allProducts,
    filterType,
    lowStockOnly,
    query,
  ];
}

final class InventoryError extends InventoryState {
  final String message;

  const InventoryError(this.message);

  @override
  List<Object?> get props => [message];
}
