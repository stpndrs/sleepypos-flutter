class CustomerModel {
  String id;
  String name;
  String email;
  String phone;
  String address;
  bool isActive;

  CustomerModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.isActive = true,
  });
}
