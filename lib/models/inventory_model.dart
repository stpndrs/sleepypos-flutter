class InventoryModel {
  String id;
  String name;
  String location;
  int capacity;
  String notes;
  bool isActive;

  InventoryModel({
    required this.id,
    required this.name,
    required this.location,
    required this.capacity,
    required this.notes,
    this.isActive = true,
  });
}
