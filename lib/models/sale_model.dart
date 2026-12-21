class SaleItemModel {
  String description;
  int price;
  int quantity;
  String unit;
  String? image;

  SaleItemModel({
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    this.image,
  });

  int get subtotal => price * quantity;
}

class SaleModel {
  String id;
  String code;
  String customerName;
  DateTime date;
  String notes;
  String status; // draft | selesai
  String? paymentMethod;
  String? paymentProof;
  List<SaleItemModel> items;

  SaleModel({
    required this.id,
    required this.code,
    required this.customerName,
    required this.date,
    required this.notes,
    required this.status,
    this.paymentMethod,
    this.paymentProof,
    required this.items,
  });

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);
  int get itemCount => items.length;
}
