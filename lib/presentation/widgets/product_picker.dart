import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/inventory_types.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

Future<Product?> showProductPicker(BuildContext context) {
  final repository = context.read<ProductRepository>();
  return showModalBottomSheet<Product>(
    context: context,
    isScrollControlled: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.8,
      child: _ProductPickerSheet(products: repository.getAll()),
    ),
  );
}

class _ProductPickerSheet extends StatefulWidget {
  final List<Product> products;

  const _ProductPickerSheet({required this.products});

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final _searchController = TextEditingController();
  ItemType? _filterType;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final lower = _query.trim().toLowerCase();
    return widget.products.where((product) {
      if (_filterType != null && product.itemType != _filterType!.value) {
        return false;
      }
      if (lower.isEmpty) return true;
      return product.name.toLowerCase().contains(lower) ||
          product.model.toLowerCase().contains(lower) ||
          product.category.toLowerCase().contains(lower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final products = _filtered;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search inventory',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _FilterChip(
                label: 'All',
                selected: _filterType == null,
                onSelected: () => setState(() => _filterType = null),
              ),
              ...ItemType.values.map(
                (type) => _FilterChip(
                  label: type.label,
                  selected: _filterType == type,
                  onSelected: () => setState(() => _filterType = type),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 16),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('No products found'))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final outOfStock = product.stockQty <= 0;
                    return ListTile(
                      enabled: !outOfStock,
                      title: Text(product.name),
                      subtitle: Text(
                        '${ItemType.fromValue(product.itemType).label} · '
                        '${product.category}'
                        '${product.model.isEmpty ? '' : ' · ${product.model}'}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatCurrency(product.price)),
                          Text(
                            outOfStock
                                ? 'Out of stock'
                                : 'Stock: ${product.stockQty}',
                            style: TextStyle(
                              fontSize: 12,
                              color: outOfStock
                                  ? Colors.red
                                  : Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                      onTap: outOfStock
                          ? null
                          : () => Navigator.pop(context, product),
                    );
                  },
                ),
        ),
      ],
    );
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
