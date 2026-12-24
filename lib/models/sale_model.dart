import 'package:sleepypos/models/sale_detail_model.dart';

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
    required this.cashier,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: json['id'],
      code: json['code'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      totalPrice: json['totalPrice'],
      proofPayment: json['proofPayment'],
      paymentMethod: json['paymentMethod'],
      discount: json['discount'],
      notes: json['notes'],
      status: json['status'],
      date: json['createdAt'],
      saleDetails: json['saleDetails'] != null
          ? List<Map<String, dynamic>>.from(json['saleDetails'])
          : null,
      cashier: json['cashier'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['code'] = this.code;
    data['customerName'] = this.customerName;
    data['customerPhone'] = this.customerPhone;
    data['totalPrice'] = this.totalPrice;
    data['proofPayment'] = this.proofPayment;
    data['paymentMethod'] = this.paymentMethod;
    data['discount'] = this.discount;
    data['notes'] = this.notes;
    data['status'] = this.status;
    data['date'] = this.date;
    data['saleDetails'] = this.saleDetails;
    data['cashier'] = this.cashier;

    return data;
  }
}
