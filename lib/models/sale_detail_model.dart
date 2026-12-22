import 'package:sleepypos/models/product_model.dart';

enum SaleDetailUnit { kg, pcs, mg, g, pack }

class SaleDetailModel {
  String id;
  String saleId;
  String productId;
  int unitPrice;
  int quantity;
  String productUnit;
  int subtotal;
  ProductModel? product;

  SaleDetailModel({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.unitPrice,
    required this.quantity,
    required this.productUnit,
    required this.subtotal,
    this.product,
  });

  factory SaleDetailModel.fromJson(Map<String, dynamic> json) {
    return SaleDetailModel(
      id: json['id'],
      saleId: json['saleId'],
      productId: json['productId'],
      unitPrice: json['unitPrice'],
      quantity: json['quantity'],
      productUnit: json['productUnit'],
      subtotal: json['subtotal'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['saleId'] = this.saleId;
    data['productId'] = this.productId;
    data['unitPrice'] = this.unitPrice;
    data['quantity'] = this.quantity;
    data['productUnit'] = this.productUnit;

    return data;
  }
}
