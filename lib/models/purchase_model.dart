class PurchaseItemModel {
  String? id;
  String description;
  int price;
  int quantity;
  String unit;
  String? image;

  PurchaseItemModel({
    this.id,
    required this.description,
    required this.price,
    required this.quantity,
    required this.unit,
    this.image,
  });

  int get subtotal => price * quantity;

  factory PurchaseItemModel.fromJson(Map<String, dynamic> json) {
    return PurchaseItemModel(
      id: json['id']?.toString(),
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unit: json['units']?.toString() ?? json['unit']?.toString() ?? '',
      image: json['productImage']?.toString() ?? json['image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'description': description,
      'price': price,
      'quantity': quantity,
      'units': unit,
      'subtotal': subtotal,
      if (image != null && image!.isNotEmpty) 'productImage': image,
    };
  }
}

class PurchaseModel {
  String id;
  String code;
  String buyerName;
  DateTime date;
  String notes;
  String? paymentProof;
  int totalPayyed;
  List<PurchaseItemModel> items;

  PurchaseModel({
    required this.id,
    required this.code,
    required this.buyerName,
    required this.date,
    required this.notes,
    this.paymentProof,
    this.totalPayyed = 0,
    required this.items,
  });

  // derived: backend has no status field
  String get status =>
      (paymentProof != null && paymentProof!.isNotEmpty) ? 'selesai' : 'draft';
  String? get paymentMethod => null;

  int get total => totalPayyed > 0 ? totalPayyed : items.fold(0, (sum, item) => sum + item.subtotal);
  int get itemCount => items.length;

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['purchasingDetails'] ?? json['items'] ?? [];
    final items = (rawItems as List)
        .map((e) => PurchaseItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final parsedDate = json['date'] != null
        ? DateTime.tryParse(json['date'].toString())
        : null;

    return PurchaseModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      buyerName: json['buyerName']?.toString() ?? '',
      date: parsedDate ?? DateTime.now(),
      notes: json['notes']?.toString() ?? '',
      paymentProof: json['paymentProof']?.toString(),
      totalPayyed: (json['totalPayyed'] as num?)?.toInt() ?? 0,
      items: items,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'buyerName': buyerName,
      'totalPayyed': total,
      if (paymentProof != null && paymentProof!.isNotEmpty)
        'paymentProof': paymentProof,
      'date': date.toIso8601String(),
      'notes': notes,
      'purchasingDetails': items.map((e) => e.toJson()).toList(),
    };
  }
}
