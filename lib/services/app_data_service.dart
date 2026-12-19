import '../data/repositories/order_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/stock_movement_repository.dart';

class AppDataService {
  final OrderRepository _orderRepository;
  final ProductRepository _productRepository;
  final StockMovementRepository _stockMovementRepository;
  final SettingsRepository _settingsRepository;

  AppDataService(
    this._orderRepository,
    this._productRepository,
    this._stockMovementRepository,
    this._settingsRepository,
  );

  Future<void> clearOrders() async {
    await _orderRepository.clear();
    final settings = _settingsRepository.get();
    await _settingsRepository.update(settings.copyWith(invoiceCounter: 0));
  }

  Future<void> clearInventory() async {
    await _stockMovementRepository.clear();
    await _productRepository.clear();
  }
}
