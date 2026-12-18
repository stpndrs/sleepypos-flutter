class ProductModel {
  String id;
  String name;
  String code;
  int price;
  String unit;
  String category;
  String? images;
  String? notes;
  bool isActive;
  List<dynamic>? inventories;

  ProductModel({
    required this.id,
    required this.name,
    required this.code,
    required this.price,
    required this.unit,
    required this.category,
    this.images,
    this.notes,
    this.isActive = true,
    this.inventories,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      price: json['price'],
      unit: json['unit'],
      category: json['category'],
      images: json['images'],
      notes: json['notes'],
      isActive: json['isActive'],
      inventories: json['inventories'] != null
          ? List<Map<String, dynamic>>.from(json['inventories'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['code'] = this.code;
    data['price'] = this.price;
    data['unit'] = this.unit;
    data['category'] = this.category;
    data['images'] = this.images;
    data['notes'] = this.notes;
    data['isActive'] = this.isActive;
    data['inventories'] = this.inventories;

    return data;
  }
}
