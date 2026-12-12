import 'package:flutter/material.dart';

import '../../../data/models/product.dart';

enum StockActionMode { stockIn, stockOut, adjust }

class StockActionRequest {
  final StockActionMode mode;
  final int quantity;
  final double unitCost;
  final String note;

  const StockActionRequest({
    required this.mode,
    required this.quantity,
    this.unitCost = 0,
    this.note = '',
  });
}

Future<StockActionRequest?> showStockActionDialog({
  required BuildContext context,
  required Product product,
  required StockActionMode mode,
}) {
  return showDialog<StockActionRequest>(
    context: context,
    builder: (_) => _StockActionDialog(product: product, mode: mode),
  );
}

class _StockActionDialog extends StatefulWidget {
  final Product product;
  final StockActionMode mode;

  const _StockActionDialog({required this.product, required this.mode});

  @override
  State<_StockActionDialog> createState() => _StockActionDialogState();
}

class _StockActionDialogState extends State<_StockActionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  final _unitCostController = TextEditingController();
  final _noteController = TextEditingController();

  bool get _isAdjust => widget.mode == StockActionMode.adjust;
  bool get _isStockIn => widget.mode == StockActionMode.stockIn;

  String get _title {
    switch (widget.mode) {
      case StockActionMode.stockIn:
        return 'Stock In';
      case StockActionMode.stockOut:
        return 'Stock Out';
      case StockActionMode.adjust:
        return 'Adjust Stock';
    }
  }

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: _isAdjust ? widget.product.stockQty.toString() : '',
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitCostController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.product.name} · Current stock: ${widget.product.stockQty}',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  labelText: _isAdjust ? 'New quantity' : 'Quantity',
                ),
                keyboardType: TextInputType.number,
                autofocus: true,
                validator: _validateQuantity,
              ),
              if (_isStockIn) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _unitCostController,
                  decoration: const InputDecoration(
                    labelText: 'Unit cost (optional)',
                    prefixText: '₹ ',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: _validateUnitCost,
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note'),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: Text(_title)),
      ],
    );
  }

  String? _validateQuantity(String? value) {
    final quantity = int.tryParse(value?.trim() ?? '');
    if (quantity == null) return 'Enter a valid quantity';
    if (_isAdjust) {
      if (quantity < 0) return 'Quantity cannot be negative';
      return null;
    }
    if (quantity <= 0) return 'Quantity must be greater than zero';
    return null;
  }

  String? _validateUnitCost(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final cost = double.tryParse(value.trim());
    if (cost == null || cost < 0) return 'Enter a valid cost';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final quantity = int.parse(_quantityController.text.trim());
    final unitCost = double.tryParse(_unitCostController.text.trim()) ?? 0;
    Navigator.pop(
      context,
      StockActionRequest(
        mode: widget.mode,
        quantity: quantity,
        unitCost: unitCost,
        note: _noteController.text.trim(),
      ),
    );
  }
}
