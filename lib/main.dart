import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'data/hive_setup.dart';
import 'data/repositories/customer_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/stock_movement_repository.dart';
import 'presentation/bloc/billing/billing_bloc.dart';
import 'presentation/bloc/customer/customer_bloc.dart';
import 'presentation/bloc/inventory/inventory_bloc.dart';
import 'presentation/bloc/order/order_bloc.dart';
import 'presentation/bloc/product/product_bloc.dart';
import 'presentation/bloc/settings/settings_bloc.dart';
import 'services/app_data_service.dart';
import 'services/bill_pdf_service.dart';
import 'services/inventory_service.dart';
import 'services/whatsapp_share_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final boxes = await HiveSetup.init();

  final customerRepo = CustomerRepository(boxes.customers);
  final productRepo = ProductRepository(boxes.products);
  final orderRepo = OrderRepository(boxes.orders, boxes.settings);
  final settingsRepo = SettingsRepository(boxes.settings);
  final stockMovementRepo = StockMovementRepository(boxes.stockMovements);
  final inventoryService = InventoryService(productRepo, stockMovementRepo);
  final appDataService = AppDataService(
    orderRepo,
    productRepo,
    stockMovementRepo,
    settingsRepo,
  );
  final billPdfService = BillPdfService();
  final whatsAppShareService = WhatsAppShareService();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: customerRepo),
        RepositoryProvider.value(value: productRepo),
        RepositoryProvider.value(value: orderRepo),
        RepositoryProvider.value(value: settingsRepo),
        RepositoryProvider.value(value: stockMovementRepo),
        RepositoryProvider.value(value: inventoryService),
        RepositoryProvider.value(value: appDataService),
        RepositoryProvider.value(value: billPdfService),
        RepositoryProvider.value(value: whatsAppShareService),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsBloc(settingsRepo)),
          BlocProvider(create: (_) => CustomerBloc(customerRepo)),
          BlocProvider(create: (_) => ProductBloc(productRepo)),
          BlocProvider(create: (_) => InventoryBloc(productRepo)),
          BlocProvider(create: (_) => OrderBloc(orderRepo, inventoryService)),
          BlocProvider(
            create: (_) =>
                BillingBloc(orderRepo, customerRepo, inventoryService),
          ),
        ],
        child: const App(),
      ),
    ),
  );
}
