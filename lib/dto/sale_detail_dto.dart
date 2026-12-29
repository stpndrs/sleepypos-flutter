class SaleDetailDto {
  final String? id;
  final String productId;
  final int unitPrice;
  final int quantity;
  final String productUnit;
  final int subtotal;

  SaleDetailDto({
    this.id,
    required this.productId,
    required this.unitPrice,
    required this.quantity,
    required this.productUnit,
    required this.subtotal,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'productId': productId,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'productUnit': productUnit,
      'subtotal': subtotal,
    };
  }
}