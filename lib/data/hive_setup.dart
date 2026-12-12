import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../core/constants/app_constants.dart';
import '../hive_registrar.g.dart';
import 'models/customer.dart';
import 'models/order.dart';
import 'models/product.dart';
import 'models/settings.dart';
import 'models/stock_movement.dart';

class HiveSetup {
  HiveSetup._();

  static Future<HiveBoxes> init() async {
    await Hive.initFlutter();

    Hive.registerAdapters();

    final customersBox = await Hive.openBox<Customer>(boxCustomers);
    final productsBox = await Hive.openBox<Product>(boxProducts);
    final ordersBox = await Hive.openBox<Order>(boxOrders);
    final settingsBox = await Hive.openBox<Settings>(boxSettings);
    final stockMovementsBox = await Hive.openBox<StockMovement>(
      boxStockMovements,
    );

    if (settingsBox.isEmpty) {
      await settingsBox.put('singleton', Settings.defaults());
    }

    return HiveBoxes(
      customers: customersBox,
      products: productsBox,
      orders: ordersBox,
      settings: settingsBox,
      stockMovements: stockMovementsBox,
    );
  }
}

class HiveBoxes {
  final Box<Customer> customers;
  final Box<Product> products;
  final Box<Order> orders;
  final Box<Settings> settings;
  final Box<StockMovement> stockMovements;

  const HiveBoxes({
    required this.customers,
    required this.products,
    required this.orders,
    required this.settings,
    required this.stockMovements,
  });
}
