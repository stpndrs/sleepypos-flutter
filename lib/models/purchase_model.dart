class PurchaseItemModel {
  String description;
  int price;
  int quantity;
  String unit;
  String? image;

  PurchaseItemModel({
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    this.image,
  });

  int get subtotal => price * quantity;
}

class PurchaseModel {
  String id;
  String code;
  String buyerName;
  DateTime date;
  String notes;
  String status; // draft | selesai
  String? paymentMethod;
  String? paymentProof;
  List<PurchaseItemModel> items;

  PurchaseModel({
    required this.id,
    required this.code,
    required this.buyerName,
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
