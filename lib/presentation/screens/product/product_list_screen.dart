import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/inventory_types.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/product.dart';
import '../../../services/inventory_service.dart';
import '../../bloc/inventory/inventory_bloc.dart';
import '../../bloc/inventory/inventory_event.dart';
import '../../bloc/inventory/inventory_state.dart';
import '../../bloc/product/product_bloc.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/responsive_scaffold.dart';
import 'product_form_screen.dart';
import 'stock_action_dialog.dart';
import 'stock_movement_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  Product? _selectedProduct;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryBloc>().add(const LoadInventory());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tablet = ResponsiveScaffold.isTablet(context);

    return ResponsiveScaffold(
      title: 'Inventory',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, null),
        child: const Icon(Icons.add),
      ),
      master: _buildMaster(context),
      detail: tablet ? _buildDetail(context) : null,
    );
  }

  Widget _buildMaster(BuildContext context) {
    return BlocBuilder<InventoryBloc, InventoryState>(
      builder: (context, state) {
        if (state is InventoryLoading) return const LoadingIndicator();
        if (state is InventoryError) {
          return Center(child: Text(state.message));
        }
        if (state is InventoryLoaded) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search inventory',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (query) {
                    context.read<InventoryBloc>().add(SearchInventory(query));
                  },
                ),
              ),
              _buildFilters(context, state),
              const Divider(height: 8),
              Expanded(
                child: state.products.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        message: 'No products found',
                        actionLabel: 'Add Product',
                        onAction: () => _openForm(context, null),
                      )
                    : ListView.builder(
                        itemCount: state.products.length,
                        itemBuilder: (context, index) {
                          final product = state.products[index];
                          return _InventoryTile(
                            product: product,
                            isSelected: _selectedProduct?.id == product.id,
                            onTap: () => _openForm(context, product),
                            onEdit: () => _openForm(context, product),
                            onStockIn: () => _runStockAction(
                              product,
                              StockActionMode.stockIn,
                            ),
                            onStockOut: () => _runStockAction(
                              product,
                              StockActionMode.stockOut,
                            ),
                            onAdjust: () => _runStockAction(
                              product,
                              StockActionMode.adjust,
                            ),
                            onHistory: () => _openHistory(context, product),
                            onDelete: () => _deleteProduct(product),
                          );
                        },
                      ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildFilters(BuildContext context, InventoryLoaded state) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _FilterChip(
            label: 'All',
            selected: state.filterType == null && !state.lowStockOnly,
            onSelected: () => _applyFilter(context, null, false),
          ),
          ...ItemType.values.map(
            (type) => _FilterChip(
              label: type.label,
              selected: state.filterType == type && !state.lowStockOnly,
              onSelected: () => _applyFilter(context, type, false),
            ),
          ),
          _FilterChip(
            label: 'Low Stock',
            selected: state.lowStockOnly,
            onSelected: () =>
                _applyFilter(context, state.filterType, !state.lowStockOnly),
          ),
        ],
      ),
    );
  }

  void _applyFilter(BuildContext context, ItemType? type, bool lowStockOnly) {
    context.read<InventoryBloc>().add(
      SetInventoryFilter(type: type, lowStockOnly: lowStockOnly),
    );
  }

  Widget _buildDetail(BuildContext context) {
    if (!_isAdding && _selectedProduct == null) {
      return const Center(child: Text('Select a product'));
    }

    return ProductFormScreen(product: _selectedProduct, onSaved: _onFormSaved);
  }

  void _onFormSaved() {
    context.read<InventoryBloc>().add(const LoadInventory());
    setState(() {
      _selectedProduct = null;
      _isAdding = false;
    });
  }

  void _openForm(BuildContext context, Product? product) {
    if (ResponsiveScaffold.isTablet(context)) {
      setState(() {
        _selectedProduct = product;
        _isAdding = product == null;
      });
    } else {
      final inventoryBloc = context.read<InventoryBloc>();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<ProductBloc>(),
            child: ProductFormScreen(product: product),
          ),
        ),
      ).then((_) {
        if (mounted) {
          inventoryBloc.add(const LoadInventory());
        }
      });
    }
  }

  Future<void> _runStockAction(Product product, StockActionMode mode) async {
    final request = await showStockActionDialog(
      context: context,
      product: product,
      mode: mode,
    );
    if (request == null || !mounted) return;

    final service = context.read<InventoryService>();
    try {
      switch (request.mode) {
        case StockActionMode.stockIn:
          await service.stockIn(
            product.id,
            request.quantity,
            unitCost: request.unitCost,
            note: request.note,
          );
          break;
        case StockActionMode.stockOut:
          await service.stockOut(
            product.id,
            request.quantity,
            note: request.note,
          );
          break;
        case StockActionMode.adjust:
          await service.adjustStock(
            product.id,
            request.quantity,
            note: request.note,
          );
          break;
      }
      if (!mounted) return;
      context.read<InventoryBloc>().add(const LoadInventory());
      setState(() => _selectedProduct = null);
    } catch (e) {
      if (!mounted) return;
      final message = e is InventoryException ? e.message : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
      );
    }
  }

  void _openHistory(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StockMovementScreen(product: product)),
    );
  }

  Future<void> _deleteProduct(Product product) async {
    final confirm = await showConfirmDialog(
      context: context,
      title: 'Delete Product',
      message: 'Delete ${product.name}?',
    );
    if (confirm != true || !mounted) return;

    try {
      await context.read<InventoryService>().deleteProduct(product.id);
      if (!mounted) return;
      context.read<InventoryBloc>().add(const LoadInventory());
      if (_selectedProduct?.id == product.id) {
        setState(() => _selectedProduct = null);
      }
    } catch (e) {
      if (!mounted) return;
      final message = e is InventoryException ? e.message : e.toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red.shade700),
      );
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _InventoryTile extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onStockIn;
  final VoidCallback onStockOut;
  final VoidCallback onAdjust;
  final VoidCallback onHistory;
  final VoidCallback onDelete;

  const _InventoryTile({
    required this.product,
    required this.isSelected,
    required this.onTap,
    required this.onEdit,
    required this.onStockIn,
    required this.onStockOut,
    required this.onAdjust,
    required this.onHistory,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final itemType = ItemType.fromValue(product.itemType);
    final lowStock =
        product.lowStockThreshold > 0 &&
        product.stockQty <= product.lowStockThreshold;
    final outOfStock = product.stockQty <= 0;

    return ListTile(
      selected: isSelected,
      leading: CircleAvatar(
        backgroundColor: _typeColor(itemType).withValues(alpha: 0.12),
        child: Icon(_typeIcon(itemType), color: _typeColor(itemType)),
      ),
      title: Text(
        product.model.isEmpty
            ? product.name
            : '${product.name} · ${product.model}',
      ),
      subtitle: Text(
        '${itemType.label} · ${product.category} — '
        '${formatCurrency(product.price)}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color:
                  (outOfStock
                          ? Colors.red
                          : lowStock
                          ? Colors.orange
                          : Colors.green)
                      .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Stock ${product.stockQty}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: outOfStock
                    ? Colors.red.shade700
                    : lowStock
                    ? Colors.orange.shade800
                    : Colors.green.shade700,
              ),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  onEdit();
                  break;
                case 'in':
                  onStockIn();
                  break;
                case 'out':
                  onStockOut();
                  break;
                case 'adjust':
                  onAdjust();
                  break;
                case 'history':
                  onHistory();
                  break;
                case 'delete':
                  onDelete();
                  break;
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'in', child: Text('Stock In')),
              PopupMenuItem(value: 'out', child: Text('Stock Out')),
              PopupMenuItem(value: 'adjust', child: Text('Adjust Stock')),
              PopupMenuItem(value: 'history', child: Text('Stock History')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  IconData _typeIcon(ItemType type) {
    switch (type) {
      case ItemType.cooler:
        return Icons.ac_unit;
      case ItemType.pump:
        return Icons.water_drop_outlined;
      case ItemType.motor:
        return Icons.electric_bolt;
    }
  }

  Color _typeColor(ItemType type) {
    switch (type) {
      case ItemType.cooler:
        return Colors.blue;
      case ItemType.pump:
        return Colors.teal;
      case ItemType.motor:
        return Colors.deepOrange;
    }
  }
}
