class UserModel {
  String id;
  String name;
  String username;
  String email;
  String phone;
  String role;
  bool isActive;

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.role,
    this.isActive = true,
  });
}
