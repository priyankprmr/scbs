import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/inventory_types.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final ProductRepository _productRepository;

  ItemType? _filterType;
  bool _lowStockOnly = false;
  String _query = '';

  InventoryBloc(this._productRepository) : super(const InventoryInitial()) {
    on<LoadInventory>(_onLoadInventory);
    on<SetInventoryFilter>(_onSetFilter);
    on<SearchInventory>(_onSearch);
  }

  void _onLoadInventory(LoadInventory event, Emitter<InventoryState> emit) {
    _emitFiltered(emit);
  }

  void _onSetFilter(SetInventoryFilter event, Emitter<InventoryState> emit) {
    _filterType = event.type;
    _lowStockOnly = event.lowStockOnly;
    _emitFiltered(emit);
  }

  void _onSearch(SearchInventory event, Emitter<InventoryState> emit) {
    _query = event.query;
    _emitFiltered(emit);
  }

  void _emitFiltered(Emitter<InventoryState> emit) {
    emit(const InventoryLoading());
    try {
      final allProducts = _productRepository.getAll();
      var products = allProducts;

      if (_filterType != null) {
        products = products
            .where((product) => product.itemType == _filterType!.value)
            .toList();
      }

      if (_lowStockOnly) {
        products = products.where(_isLowStock).toList();
      }

      if (_query.trim().isNotEmpty) {
        final lower = _query.trim().toLowerCase();
        products = products.where((product) {
          return product.name.toLowerCase().contains(lower) ||
              product.model.toLowerCase().contains(lower) ||
              product.category.toLowerCase().contains(lower) ||
              (product.size?.toLowerCase().contains(lower) ?? false);
        }).toList();
      }

      products.sort((a, b) {
        final aLow = _isLowStock(a);
        final bLow = _isLowStock(b);
        if (aLow != bLow) return aLow ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

      emit(
        InventoryLoaded(
          products: products,
          allProducts: allProducts,
          filterType: _filterType,
          lowStockOnly: _lowStockOnly,
          query: _query,
        ),
      );
    } catch (e) {
      emit(InventoryError(e.toString()));
    }
  }

  bool _isLowStock(Product product) =>
      product.lowStockThreshold > 0 &&
      product.stockQty <= product.lowStockThreshold;
}
