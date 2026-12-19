import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/settings.dart';
import '../../../services/app_data_service.dart';
import '../../bloc/inventory/inventory_bloc.dart';
import '../../bloc/inventory/inventory_event.dart';
import '../../bloc/order/order_bloc.dart';
import '../../bloc/order/order_event.dart';
import '../../bloc/product/product_bloc.dart';
import '../../bloc/product/product_event.dart';
import '../../bloc/settings/settings_bloc.dart';
import '../../bloc/settings/settings_event.dart';
import '../../bloc/settings/settings_state.dart';
import '../../widgets/confirm_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: context.read<SettingsBloc>()..add(const LoadSettings()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state is SettingsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is SettingsLoaded) {
              return _SettingsForm(settings: state.settings);
            }
            if (state is SettingsError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _SettingsForm extends StatefulWidget {
  final Settings settings;

  const _SettingsForm({required this.settings});

  @override
  State<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<_SettingsForm> {
  late final TextEditingController _businessNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _prefixController;
  late final TextEditingController _guaranteeMonthsController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController(
      text: widget.settings.businessName,
    );
    _addressController = TextEditingController(text: widget.settings.address);
    _phoneController = TextEditingController(text: widget.settings.phone);
    _prefixController = TextEditingController(
      text: widget.settings.invoicePrefix,
    );
    _guaranteeMonthsController = TextEditingController(
      text: widget.settings.guaranteeMonths.toString(),
    );
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _prefixController.dispose();
    _guaranteeMonthsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _businessNameController,
            decoration: const InputDecoration(labelText: 'Business Name'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Address'),
            maxLines: 2,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Phone'),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _prefixController,
            decoration: const InputDecoration(labelText: 'Invoice Prefix'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _guaranteeMonthsController,
            decoration: const InputDecoration(
              labelText: 'Motor Pump Guarantee (Months)',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 32),
          ElevatedButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'Clear App Data',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Permanently delete local data. This cannot be undone.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _clearOrders,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear Orders'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _clearInventory,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear Inventory'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  Future<void> _clearOrders() async {
    final confirm = await showConfirmDialog(
      context: context,
      title: 'Clear Orders',
      message:
          'This will permanently delete all bills and orders, and reset the invoice counter. This cannot be undone.',
      confirmLabel: 'Clear Orders',
    );
    if (confirm != true || !mounted) return;

    try {
      await context.read<AppDataService>().clearOrders();
      if (!mounted) return;
      context.read<SettingsBloc>().add(const LoadSettings());
      context.read<OrderBloc>().add(const LoadOrders());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Orders cleared')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to clear orders: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _clearInventory() async {
    final confirm = await showConfirmDialog(
      context: context,
      title: 'Clear Inventory',
      message:
          'This will permanently delete all inventory products and stock history. This cannot be undone.',
      confirmLabel: 'Clear Inventory',
    );
    if (confirm != true || !mounted) return;

    try {
      await context.read<AppDataService>().clearInventory();
      if (!mounted) return;
      context.read<ProductBloc>().add(const LoadProducts());
      context.read<InventoryBloc>().add(const LoadInventory());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Inventory cleared')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to clear inventory: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.settings.copyWith(
      businessName: _businessNameController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      invoicePrefix: _prefixController.text.trim(),
      guaranteeMonths:
          int.tryParse(_guaranteeMonthsController.text.trim()) ?? 6,
    );

    context.read<SettingsBloc>().add(UpdateSettings(updated));
    Navigator.pop(context);
  }
}
