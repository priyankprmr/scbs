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
