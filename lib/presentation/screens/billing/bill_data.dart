class BillRow {
  final String particular;
  final String qty;
  final String rate;
  final String amount;

  const BillRow({
    required this.particular,
    required this.qty,
    required this.rate,
    required this.amount,
  });
}

class BillData {
  final String date;
  final String customerName;
  final String customerPhone;
  final List<BillRow> rows;
  final int guaranteeMonths;
  final double total;

  const BillData({
    required this.date,
    required this.customerName,
    required this.customerPhone,
    required this.rows,
    required this.guaranteeMonths,
    required this.total,
  });
}
