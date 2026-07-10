class FoodModel {
  final String id;
  final String name;
  final int price;
  final String category;
  final String? image;
  final String status;
  final int stock;

  FoodModel({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.image,
    this.status = 'tersedia',
    this.stock = 20,
  });

  /// Mengubah data objek ke format Map untuk dikirim/disimpan di Firebase Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'category': category,
      'image': image,
      'status': status,
      'stock': stock,
    };
  }

  /// Membaca dan mengonversi data dari Firebase Firestore (Map) menjadi objek model Flutter
  factory FoodModel.fromMap(String id, Map<String, dynamic> map) {
    return FoodModel(
      id: id,
      name: map['name'] ?? '',
      price: map['price'] ?? 0,
      category: map['category'] ?? 'makanan',
      image: map['image'],
      status: map['status'] ?? 'tersedia',
      stock: map['stock'] ?? 0,
    );
  }
}