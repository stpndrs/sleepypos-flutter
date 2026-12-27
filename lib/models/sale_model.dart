enum SalePaymentMethod { cash, transfer, qris }

enum SaleStatus { po, draft, cancel, paid }

class Cashier {
  String id;
  String name;

  Cashier({required this.id, required this.name});
}

class SaleModel {
  String id;
  String code;
  String? customerName;
  String? customerPhone;
  int totalPrice;
  String? proofPayment;
  String paymentMethod;
  int? discount;
  String? notes;
  String status;
  String date;
  List<Map<String, dynamic>>? saleDetails;
  dynamic cashier;

  SaleModel({
    required this.id,
    required this.code,
    this.customerName,
    this.customerPhone,
    required this.totalPrice,
    this.proofPayment,
    required this.paymentMethod,
    this.discount,
    this.notes,
    required this.status,
    required this.date,
    this.saleDetails,
    this.cashier,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      customerName: json['customerName']?.toString(),
      customerPhone: json['customerPhone']?.toString(),
      totalPrice: int.tryParse(json['totalPrice']?.toString() ?? '0') ?? 0,
      proofPayment: json['proofPayment']?.toString(),
      paymentMethod: json['paymentMethod']?.toString() ?? 'cash',
      discount: json['discount'] != null
          ? int.tryParse(json['discount'].toString())
          : null,
      notes: json['notes']?.toString(),
      status: json['status']?.toString() ?? 'draft',
      date: json['createdAt']?.toString() ?? '',
      saleDetails: json['saleDetails'] != null
          ? List<Map<String, dynamic>>.from(json['saleDetails'])
          : null,
      cashier: json['cashier'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'totalPrice': totalPrice,
      'proofPayment': proofPayment,
      'paymentMethod': paymentMethod,
      'discount': discount,
      'notes': notes,
      'status': status,
      'date': date,
      'saleDetails': saleDetails,
      'cashier': cashier,
    };
  }
}