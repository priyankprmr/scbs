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
  late final TextEditingController _descriptionController;
  late ItemType _selectedType;
  late String _selectedCategory;
  late String _selectedSize;
  final _formKey = GlobalKey<FormState>();

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _modelController = TextEditingController(text: widget.product?.model ?? '');
    _descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );
    _selectedType = ItemType.fromValue(widget.product?.itemType ?? 'cooler');
    final existing = widget.product?.category ?? '';
    _selectedCategory = existing.isNotEmpty
        ? existing
        : defaultItemSubtypes[_selectedType]!.first;
    _selectedSize = widget.product?.size ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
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

  List<String> get _sizeOptions {
    final options = [...productSizes];
    if (_selectedSize.isNotEmpty && !options.contains(_selectedSize)) {
      options.insert(0, _selectedSize);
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
            DropdownButtonFormField<String>(
              initialValue: _selectedSize,
              decoration: const InputDecoration(labelText: 'Size'),
              items: [
                const DropdownMenuItem(value: '', child: Text('None')),
                ..._sizeOptions.map(
                  (s) => DropdownMenuItem(value: s, child: Text(s)),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedSize = value ?? '');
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

  void _save(ProductBloc bloc) {
    if (!_formKey.currentState!.validate()) return;

    final size = _selectedSize.trim().isEmpty ? null : _selectedSize.trim();

    if (isEdit) {
      bloc.add(
        UpdateProduct(
          widget.product!.copyWith(
            name: _nameController.text.trim(),
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            itemType: _selectedType.value,
            model: _modelController.text.trim(),
            size: size,
            clearSize: size == null,
          ),
        ),
      );
    } else {
      bloc.add(
        AddProduct(
          Product.create(
            name: _nameController.text.trim(),
            category: _selectedCategory,
            description: _descriptionController.text.trim(),
            itemType: _selectedType.value,
            model: _modelController.text.trim(),
            size: size,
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
