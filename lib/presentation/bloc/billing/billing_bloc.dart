import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/customer.dart';
import '../../../data/models/order.dart';
import '../../../data/repositories/customer_repository.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../services/inventory_service.dart';
import 'billing_event.dart';
import 'billing_state.dart';

class BillingBloc extends Bloc<BillingEvent, BillingState> {
  final OrderRepository _orderRepository;
  final CustomerRepository _customerRepository;
  final InventoryService _inventoryService;

  BillingBloc(
    this._orderRepository,
    this._customerRepository,
    this._inventoryService,
  ) : super(const BillingInitial()) {
    on<SaveBill>(_onSaveBill);
    on<ClearBill>(_onClearBill);
  }

  Future<void> _onSaveBill(SaveBill event, Emitter<BillingState> emit) async {
    emit(const BillingSaving());

    try {
      _inventoryService.validateSale(event.items);

      final customers = _customerRepository.search(event.customerPhone.trim());
      final existingCustomer = customers
          .where((c) => c.phone.trim() == event.customerPhone.trim())
          .firstOrNull;

      String customerId;
      if (existingCustomer != null) {
        customerId = existingCustomer.id;
      } else {
        final newCustomer = Customer.create(
          name: event.customerName.trim(),
          phone: event.customerPhone.trim(),
        );
        await _customerRepository.insert(newCustomer);
        customerId = newCustomer.id;
      }

      final invoiceNo = _orderRepository.generateInvoiceNo();

      final order = Order.create(
        invoiceNo: invoiceNo,
        customerId: customerId,
        customerName: event.customerName.trim(),
        customerPhone: event.customerPhone.trim(),
        items: event.items,
        discount: 0,
      );

      await _orderRepository.insert(order);

      try {
        await _inventoryService.applySale(order);
      } catch (_) {
        await _orderRepository.delete(order.id);
        rethrow;
      }

      emit(BillingSaved(order));
    } catch (e) {
      final message = e is InventoryException ? e.message : e.toString();
      emit(BillingError(message));
    }
  }

  void _onClearBill(ClearBill event, Emitter<BillingState> emit) {
    emit(const BillingInitial());
  }
}
