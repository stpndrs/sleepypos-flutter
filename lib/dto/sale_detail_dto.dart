import 'package:sleepypos/models/sale_detail_model.dart';

class SaleDetailDto {
  String productId;
  int unitPrice;
  int quantity;
  SaleDetailUnit productUnit;
  int subtotal;

  SaleDetailDto({
    required this.productId,
    required this.unitPrice,
    required this.quantity,
    required this.productUnit,
    required this.subtotal,
  });
}
