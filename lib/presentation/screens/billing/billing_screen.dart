import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/order.dart';
import '../../../data/models/order_item.dart';
import '../../../data/models/product.dart';
import '../../../services/bill_pdf_service.dart';
import '../../../services/whatsapp_share_service.dart';
import '../../bloc/billing/billing_bloc.dart';
import '../../bloc/billing/billing_event.dart';
import '../../bloc/billing/billing_state.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/product_picker.dart';
import 'bill_data.dart';
import 'bill_document.dart';
import 'bill_pdf_viewer_screen.dart';

class _ItemRowControllers {
  final TextEditingController particular = TextEditingController();
  final TextEditingController qty = TextEditingController();
  final TextEditingController rate = TextEditingController();

  String productId = '';
  String? linkedProductName;
  int? _availableStock;

  bool get isLinked =>
      linkedProductName != null && particular.text.trim() == linkedProductName;

  int? get availableStock => isLinked ? _availableStock : null;

  void selectProduct(Product product) {
    productId = product.id;
    final displayName = product.displayName;
    linkedProductName = displayName;
    _availableStock = product.stockQty;
    particular.text = displayName;
    if (qty.text.trim().isEmpty) qty.text = '1';
  }

  String get amount {
    final q = double.tryParse(qty.text);
    final r = double.tryParse(rate.text);
    if (q == null || r == null) return '\u2014';
    return '\u20B9${(q * r).toStringAsFixed(0)}';
  }

  void dispose() {
    particular.dispose();
    qty.dispose();
    rate.dispose();
  }

  OrderItem? toOrderItem() {
    final name = particular.text.trim();
    final q = int.tryParse(qty.text.trim());
    final r = double.tryParse(rate.text.trim());
    if (name.isEmpty || q == null || r == null || q <= 0 || r <= 0) {
      return null;
    }
    return OrderItem(
      productId: isLinked ? productId : '',
      productName: name,
      price: r,
      quantity: q,
      subtotal: r * q,
    );
  }
}

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final _msController = TextEditingController();
  final _moController = TextEditingController();
  final List<_ItemRowControllers> _itemRows = [_ItemRowControllers()];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadSettings());
    for (final row in _itemRows) {
      row.particular.addListener(_onRowChanged);
      row.qty.addListener(_onRowChanged);
      row.rate.addListener(_onRowChanged);
    }
  }

  @override
  void dispose() {
    _msController.dispose();
    _moController.dispose();
    for (final row in _itemRows) {
      row.particular.removeListener(_onRowChanged);
      row.qty.removeListener(_onRowChanged);
      row.rate.removeListener(_onRowChanged);
      row.dispose();
    }
    super.dispose();
  }

  void _onRowChanged() {
    setState(() {});
  }

  void _addRow() {
    final newRow = _ItemRowControllers();
    newRow.particular.addListener(_onRowChanged);
    newRow.qty.addListener(_onRowChanged);
    newRow.rate.addListener(_onRowChanged);
    setState(() => _itemRows.add(newRow));
  }

  void _removeRow(int index) {
    setState(() {
      final row = _itemRows[index];
      row.particular.removeListener(_onRowChanged);
      row.qty.removeListener(_onRowChanged);
      row.rate.removeListener(_onRowChanged);
      row.dispose();
      _itemRows.removeAt(index);
    });
  }

  double _calculateTotal() {
    double total = 0;
    for (final row in _itemRows) {
      final q = double.tryParse(row.qty.text.trim());
      final r = double.tryParse(row.rate.text.trim());
      if (q != null && r != null && q > 0 && r > 0) {
        total += q * r;
      }
    }
    return total;
  }

  String? _validate() {
    final nameError = validateRequired(_msController.text);
    if (nameError != null) return 'Customer name is required';

    final phoneError = validatePhone(_moController.text);
    if (phoneError != null) return phoneError;

    final validRows = _itemRows
        .map((r) => r.toOrderItem())
        .where((oi) => oi != null)
        .toList();
    if (validRows.isEmpty) {
      return 'Please add at least one item with valid particulars, qty, and rate';
    }

    for (final row in _itemRows) {
      final item = row.toOrderItem();
      if (item == null) continue;
      final stock = row.availableStock;
      if (stock != null && item.quantity > stock) {
        return 'Insufficient stock for ${item.productName}';
      }
    }
    return null;
  }

  Future<void> _validateAndSave() async {
    FocusScope.of(context).unfocus();
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    final items = _itemRows
        .map((r) => r.toOrderItem())
        .where((oi) => oi != null)
        .cast<OrderItem>()
        .toList();

    final hasUnlinked = items.any((item) => item.productId.isEmpty);
    if (hasUnlinked) {
      final proceed = await showConfirmDialog(
        context: context,
        title: 'Unlinked Items',
        message:
            'Some items are not linked to inventory. Stock will not be updated for them.',
        confirmLabel: 'Save Anyway',
      );
      if (proceed != true || !mounted) return;
    }

    context.read<BillingBloc>().add(
      SaveBill(
        customerName: _msController.text,
        customerPhone: _moController.text,
        items: items,
      ),
    );
  }

  Future<void> _pickProduct(int index) async {
    final product = await showProductPicker(context);
    if (product == null || !mounted) return;
    _itemRows[index].selectProduct(product);
    setState(() {});
  }

  BillData _buildBillData() {
    final settingsState = context.read<SettingsBloc>().state;
    final months = settingsState is SettingsLoaded
        ? settingsState.settings.guaranteeMonths
        : 6;
    return BillData(
      date: formatDate(DateTime.now()),
      customerName: _msController.text,
      customerPhone: _moController.text,
      rows: _itemRows
          .map(
            (row) => BillRow(
              particular: row.particular.text,
              qty: row.qty.text,
              rate: row.rate.text,
              amount: row.amount,
            ),
          )
          .toList(),
      guaranteeMonths: months,
      total: _calculateTotal(),
    );
  }

  void _showSavedPopup(Order order) {
    final theme = Theme.of(context);
    final pdfService = context.read<BillPdfService>();
    final whatsAppShareService = context.read<WhatsAppShareService>();
    final billData = _buildBillData();
    Uint8List? cachedPdf;
    var isGenerating = false;
    var isSharing = false;

    Future<Uint8List> ensurePdf() async {
      if (cachedPdf != null) return cachedPdf!;
      final bytes = await pdfService.buildBillPdf(context, billData);
      cachedPdf = bytes;
      return bytes;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isBusy = isGenerating || isSharing;

          Future<void> viewPdf() async {
            setDialogState(() => isGenerating = true);
            try {
              final bytes = await ensurePdf();
              if (!ctx.mounted) return;
              setDialogState(() => isGenerating = false);
              Navigator.of(ctx).push(
                MaterialPageRoute(
                  builder: (_) => BillPdfViewerScreen(pdfBytes: bytes),
                ),
              );
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() => isGenerating = false);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to generate PDF: $e'),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            }
          }

          Future<void> shareOnWhatsApp() async {
            setDialogState(() => isSharing = true);
            try {
              final bytes = await ensurePdf();
              if (!mounted) return;
              await whatsAppShareService.shareBillPdf(
                pdfBytes: bytes,
                invoiceNo: order.invoiceNo,
                customerPhone: order.customerPhone,
                total: order.grandTotal,
              );
              if (!ctx.mounted) return;
              setDialogState(() => isSharing = false);
            } on WhatsAppShareFailure catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() => isSharing = false);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(e.message),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            } catch (e) {
              if (!ctx.mounted) return;
              setDialogState(() => isSharing = false);
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to share PDF: $e'),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            }
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green.shade600,
                  size: 28,
                ),
                const SizedBox(width: 8),
                const Text('Bill Saved'),
              ],
            ),
            content: Text(
              'Order ${order.invoiceNo} has been saved successfully.',
              style: theme.textTheme.bodyMedium,
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actions: [
              OutlinedButton.icon(
                onPressed: isBusy ? null : viewPdf,
                icon: isGenerating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.picture_as_pdf, size: 20),
                label: Text(isGenerating ? 'Generating...' : 'View PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB71C1C),
                ),
              ),
              FilledButton.icon(
                onPressed: isBusy ? null : shareOnWhatsApp,
                icon: isSharing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.share, size: 20),
                label: Text(isSharing ? 'Sharing...' : 'Share on WhatsApp'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                ),
              ),
              FilledButton.icon(
                onPressed: isBusy
                    ? null
                    : () {
                        Navigator.of(ctx).pop();
                        _resetForm();
                      },
                icon: const Icon(Icons.close, size: 20),
                label: const Text('Close & Reset'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _resetForm() {
    setState(() {
      _msController.clear();
      _moController.clear();
      for (final row in _itemRows) {
        row.particular.removeListener(_onRowChanged);
        row.qty.removeListener(_onRowChanged);
        row.rate.removeListener(_onRowChanged);
        row.dispose();
      }
      _itemRows.clear();
      final newRow = _ItemRowControllers();
      newRow.particular.addListener(_onRowChanged);
      newRow.qty.addListener(_onRowChanged);
      newRow.rate.addListener(_onRowChanged);
      _itemRows.add(newRow);
      _isSaving = false;
    });
    context.read<BillingBloc>().add(const ClearBill());
  }

  @override
  Widget build(BuildContext context) {
    final today = formatDate(DateTime.now());
    final total = _calculateTotal();

    return BlocListener<BillingBloc, BillingState>(
      listener: (context, state) {
        if (state is BillingSaving) {
          setState(() => _isSaving = true);
        } else if (state is BillingSaved) {
          _showSavedPopup(state.order);
        } else if (state is BillingError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red.shade700,
            ),
          );
          context.read<BillingBloc>().add(const ClearBill());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New Bill'),
          actions: [
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFB71C1C),
                      ),
                    )
                  : const Icon(Icons.save),
              tooltip: 'Save Bill',
              onPressed: _isSaving ? null : _validateAndSave,
            ),
          ],
        ),
        body: Container(
          color: const Color(0xFFFEFAF6),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    const BillHeader(),
                    _CustomerBillInfo(
                      msController: _msController,
                      moController: _moController,
                      date: today,
                    ),
                    BlocBuilder<SettingsBloc, SettingsState>(
                      builder: (context, state) {
                        final months = state is SettingsLoaded
                            ? state.settings.guaranteeMonths
                            : 6;
                        return _ItemsAndTerms(
                          itemRows: _itemRows,
                          onAddRow: _addRow,
                          onRemoveRow: _removeRow,
                          onPickProduct: _pickProduct,
                          guaranteeMonths: months,
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    BillTotalCard(total: total),
                    const SizedBox(height: 12),
                    const BillFooter(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerBillInfo extends StatelessWidget {
  final TextEditingController msController;
  final TextEditingController moController;
  final String date;

  const _CustomerBillInfo({
    required this.msController,
    required this.moController,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFB71C1C)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Text(
                  'Date: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(date, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFB71C1C)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: msController,
                  decoration: const InputDecoration(
                    labelText: 'M/s.',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
                const Divider(),
                TextField(
                  controller: moController,
                  decoration: const InputDecoration(
                    labelText: 'Mo.',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ItemsAndTerms extends StatelessWidget {
  final List<_ItemRowControllers> itemRows;
  final VoidCallback onAddRow;
  final void Function(int) onRemoveRow;
  final void Function(int) onPickProduct;
  final int guaranteeMonths;

  const _ItemsAndTerms({
    required this.itemRows,
    required this.onAddRow,
    required this.onRemoveRow,
    required this.onPickProduct,
    required this.guaranteeMonths,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFB71C1C)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BillItemsHeaderRow(),
            const SizedBox(height: 6),
            ...List.generate(itemRows.length, (index) {
              return _ItemRow(
                controllers: itemRows[index],
                isLast: index == itemRows.length - 1,
                canRemove: itemRows.length > 1,
                onAdd: onAddRow,
                onRemove: () => onRemoveRow(index),
                onPick: () => onPickProduct(index),
              );
            }),
            const Divider(height: 16),
            BillTerms(guaranteeMonths: guaranteeMonths),
          ],
        ),
      ),
    );
  }
}

class _ItemRow extends StatefulWidget {
  final _ItemRowControllers controllers;
  final bool isLast;
  final bool canRemove;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onPick;

  const _ItemRow({
    required this.controllers,
    required this.isLast,
    required this.canRemove,
    required this.onAdd,
    required this.onRemove,
    required this.onPick,
  });

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  String _amount = '\u2014';

  @override
  void initState() {
    super.initState();
    _updateAmount();
    widget.controllers.qty.addListener(_updateAmount);
    widget.controllers.rate.addListener(_updateAmount);
  }

  @override
  void didUpdateWidget(covariant _ItemRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controllers != widget.controllers) {
      oldWidget.controllers.qty.removeListener(_updateAmount);
      oldWidget.controllers.rate.removeListener(_updateAmount);
      widget.controllers.qty.addListener(_updateAmount);
      widget.controllers.rate.addListener(_updateAmount);
      _updateAmount();
    }
  }

  @override
  void dispose() {
    widget.controllers.qty.removeListener(_updateAmount);
    widget.controllers.rate.removeListener(_updateAmount);
    super.dispose();
  }

  void _updateAmount() {
    setState(() => _amount = widget.controllers.amount);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: widget.isLast
                ? IconButton(
                    icon: const Icon(Icons.add_circle_outline, size: 22),
                    padding: EdgeInsets.zero,
                    color: const Color(0xFFB71C1C),
                    onPressed: widget.onAdd,
                  )
                : widget.canRemove
                ? IconButton(
                    icon: const Icon(Icons.remove_circle_outline, size: 22),
                    padding: EdgeInsets.zero,
                    color: const Color(0xFFB71C1C),
                    onPressed: widget.onRemove,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            flex: 4,
            child: _EditableField(
              controller: widget.controllers.particular,
              suffixIcon: IconButton(
                icon: Icon(
                  widget.controllers.isLinked
                      ? Icons.inventory_2
                      : Icons.inventory_2_outlined,
                  size: 18,
                  color: const Color(0xFFB71C1C),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: widget.controllers.isLinked
                    ? 'Linked to inventory'
                    : 'Link inventory product',
                onPressed: widget.onPick,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: _EditableField(
              controller: widget.controllers.qty,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: _EditableField(
              controller: widget.controllers.rate,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: Text(
              _amount,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditableField extends StatelessWidget {
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextAlign textAlign;
  final Widget? suffixIcon;

  const _EditableField({
    required this.controller,
    this.keyboardType,
    this.textAlign = TextAlign.start,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textAlign: textAlign,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        suffixIcon: suffixIcon,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFDCBABA)),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFB71C1C), width: 1.5),
        ),
      ),
    );
  }
}
