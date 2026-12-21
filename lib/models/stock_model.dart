class StockModel {
  String id;
  String productCode;
  String productName;
  int currentStock;
  int minimumStock;
  String unit;
  bool isActive;

  StockModel({
    required this.id,
    required this.productCode,
    required this.productName,
    required this.currentStock,
    required this.minimumStock,
    required this.unit,
    this.isActive = true,
  });
}
