enum ItemType {
  cooler('cooler', 'Cooler'),
  pump('pump', 'Pump'),
  motor('motor', 'Motor');

  const ItemType(this.value, this.label);

  final String value;
  final String label;

  static ItemType fromValue(String value) {
    return ItemType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ItemType.cooler,
    );
  }
}

const List<String> productSizes = [
  '12 inch',
  '14 inch',
  '16 inch',
  '18 inch',
  '26 inch',
];

const Map<ItemType, List<String>> defaultItemSubtypes = {
  ItemType.cooler: [
    'Desert Cooler',
    'Personal Cooler',
    'Tower Cooler',
    'Window Cooler',
  ],
  ItemType.pump: ['Monoblock Pump', 'Submersible Pump', 'Booster Pump'],
  ItemType.motor: ['Single Phase Motor', 'Three Phase Motor'],
};

class StockMovementType {
  static const String stockIn = 'in';
  static const String stockOut = 'out';
  static const String adjustment = 'adjustment';
  static const String sale = 'sale';
  static const String saleReturn = 'saleReturn';

  static String label(String type) {
    switch (type) {
      case stockIn:
        return 'Stock In';
      case stockOut:
        return 'Stock Out';
      case adjustment:
        return 'Adjustment';
      case sale:
        return 'Sale';
      case saleReturn:
        return 'Sale Return';
      default:
        return type;
    }
  }
}
