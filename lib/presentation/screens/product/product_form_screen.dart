import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/inventory_types.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/product.dart';
import '../../bloc/product/product_bloc.dart';
import '../../bloc/product/product_event.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  final VoidCallback? onSaved;

  const ProductFormScreen({super.key, this.product, this.onSaved});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _modelController;
  late final TextEditingController _priceController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _descriptionController;
  late ItemType _selectedType;
  late String _selectedCategory;
  final _formKey = GlobalKey<FormState>();

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _modelController = TextEditingController(text: widget.product?.model ?? '');
    _priceController = TextEditingController(
      text: widget.product != null ? widget.product!.price.toString() : '',
    );
    _purchasePriceController = TextEditingController(
      text: widget.product != null && widget.product!.purchasePrice > 0
          ? widget.product!.purchasePrice.toString()
          : '',
    );
    _stockController = TextEditingController(
      text: widget.product?.stockQty.toString() ?? '0',
    );
    _thresholdController = TextEditingController(
      text: widget.product?.lowStockThreshold.toString() ?? '0',
    );
    _descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );
    _selectedType = ItemType.fromValue(widget.product?.itemType ?? 'cooler');
    final existing = widget.product?.category ?? '';
    _selectedCategory = existing.isNotEmpty
        ? existing
        : defaultItemSubtypes[_selectedType]!.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _priceController.dispose();
    _purchasePriceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<String> get _categoryOptions {
    final options = [...defaultItemSubtypes[_selectedType]!];
    if (!options.contains(_selectedCategory)) {
      options.insert(0, _selectedCategory);
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProductBloc>();

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Product' : 'Add Product')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<ItemType>(
              initialValue: _selectedType,
              decoration: const InputDecoration(labelText: 'Item Type'),
              items: ItemType.values
                  .map(
                    (type) =>
                        DropdownMenuItem(value: type, child: Text(type.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedType = value;
                  _selectedCategory = defaultItemSubtypes[value]!.first;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: validateRequired,
              autofocus: !isEdit,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(labelText: 'Model / Brand'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(_selectedType),
              initialValue: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Subtype'),
              items: _categoryOptions
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) {
                if (value != null) _selectedCategory = value;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Selling Price',
                prefixText: '₹ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: validatePrice,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _purchasePriceController,
              decoration: const InputDecoration(
                labelText: 'Purchase Price (optional)',
                prefixText: '₹ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _validateOptionalPrice,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockController,
              enabled: !isEdit,
              decoration: InputDecoration(
                labelText: isEdit ? 'Current Stock' : 'Opening Stock',
                helperText: isEdit
                    ? 'Use stock adjustments to change stock'
                    : null,
              ),
              keyboardType: TextInputType.number,
              validator: _validateNonNegativeInt,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _thresholdController,
              decoration: const InputDecoration(
                labelText: 'Low Stock Threshold',
                helperText: 'Show a warning at or below this quantity',
              ),
              keyboardType: TextInputType.number,
              validator: _validateNonNegativeInt,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _save(bloc),
              child: Text(isEdit ? 'Update' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateOptionalPrice(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final price = double.tryParse(value.trim());
    if (price == null || price < 0) return 'Enter a valid price';
    return null;
  }

  String? _validateNonNegativeInt(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final qty = int.tryParse(value.trim());
    if (qty == null || qty < 0) return 'Enter a valid quantity';
    return null;
  }

  int _parseInt(String value) {
    final parsed = int.tryParse(value.trim());
    return parsed == null || parsed < 0 ? 0 : parsed;
  }

  double _parsePrice(String value) {
    final parsed = double.tryParse(value.trim());
    return parsed == null || parsed < 0 ? 0 : parsed;
  }

  void _save(ProductBloc bloc) {
    if (!_formKey.currentState!.validate()) return;

    final price = double.parse(_priceController.text.trim());
    final purchasePrice = _parsePrice(_purchasePriceController.text);
    final threshold = _parseInt(_thresholdController.text);

    if (isEdit) {
      bloc.add(
        UpdateProduct(
          widget.product!.copyWith(
            name: _nameController.text.trim(),
            price: price,
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            itemType: _selectedType.value,
            model: _modelController.text.trim(),
            lowStockThreshold: threshold,
            purchasePrice: purchasePrice,
          ),
        ),
      );
    } else {
      bloc.add(
        AddProduct(
          Product.create(
            name: _nameController.text.trim(),
            price: price,
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            itemType: _selectedType.value,
            model: _modelController.text.trim(),
            stockQty: _parseInt(_stockController.text),
            lowStockThreshold: threshold,
            purchasePrice: purchasePrice,
          ),
        ),
      );
    }

    if (widget.onSaved != null) {
      widget.onSaved!();
    } else {
      Navigator.pop(context);
    }
  }
}
