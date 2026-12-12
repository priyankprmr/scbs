import 'package:equatable/equatable.dart';

import '../../../core/constants/inventory_types.dart';

sealed class InventoryEvent extends Equatable {
  const InventoryEvent();

  @override
  List<Object?> get props => [];
}

final class LoadInventory extends InventoryEvent {
  const LoadInventory();
}

final class SetInventoryFilter extends InventoryEvent {
  final ItemType? type;
  final bool lowStockOnly;

  const SetInventoryFilter({this.type, this.lowStockOnly = false});

  @override
  List<Object?> get props => [type, lowStockOnly];
}

final class SearchInventory extends InventoryEvent {
  final String query;

  const SearchInventory(this.query);

  @override
  List<Object?> get props => [query];
}
