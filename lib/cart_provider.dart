import 'package:flutter/material.dart';
import 'food_model.dart';

class CartItem {
  final FoodModel food;
  int quantity;
  String notes; // <-- Menampung catatan kustom per makanan seperti di web Laravel

  CartItem({
    required this.food, 
    this.quantity = 1,
    this.notes = '',
  });
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  // State untuk Metode Pelayanan & Lokasi (Default: Ambil Sendiri)
  String _deliveryMethod = 'ambil'; 
  String _gedung = 'A';
  String _lantai = '1';
  String _ruangan = 'A101';

  List<CartItem> get items => _items;
  String get deliveryMethod => _deliveryMethod;
  String get gedung => _gedung;
  String get lantai => _lantai;
  String get ruangan => _ruangan;

  /// Menghitung total harga belanja secara otomatis
  int get totalPrice {
    return _items.fold(0, (sum, item) => sum + (item.food.price * item.quantity));
  }

  /// ⏱️ Meniru Logika Kalkulator Estimasi Waktu Tunggu dari Web Laravel
  /// Minuman (+2 menit per qty), Makanan/Snack (+5 menit per qty)
  int get estimatedTime {
    int totalMinutes = 0;
    for (var item in _items) {
      final nameLower = item.food.name.toLowerCase();
      if (nameLower.contains('es') || 
          nameLower.contains('teh') || 
          nameLower.contains('minum') || 
          nameLower.contains('jumbo') || 
          nameLower.contains('jus')) {
        totalMinutes += 2 * item.quantity; // Logika pendeteksi minuman web
      } else {
        totalMinutes += 5 * item.quantity; // Logika pendeteksi makanan web
      }
    }
    return totalMinutes;
  }

  /// Tambah item ke keranjang atau tambah quantity jika sudah ada
  void addToCart(FoodModel food) {
    int index = _items.indexWhere((item) => item.food.id == food.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(food: food));
    }
    notifyListeners();
  }

  /// Mengurangi quantity atau menghapus jika tinggal 1 (Fungsi tombol minus)
  void decreaseQuantity(String foodId) {
    int index = _items.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Update catatan kustom makanan pilihan mahasiswa
  void updateNotes(String foodId, String newNotes) {
    int index = _items.indexWhere((item) => item.food.id == foodId);
    if (index >= 0) {
      _items[index].notes = newNotes;
      notifyListeners();
    }
  }

  /// Atur metode pelayanan ('ambil' atau 'antar')
  void setDeliveryMethod(String method) {
    _deliveryMethod = method;
    notifyListeners();
  }

  /// Update data lokasi ruangan pengantaran
  void updateDeliveryLocation(String gedung, String lantai, String ruangan) {
    _gedung = gedung;
    _lantai = lantai;
    _ruangan = ruangan;
    notifyListeners();
  }

  /// Hapus satu menu hidangan sepenuhnya dari keranjang
  void removeFromCart(String foodId) {
    _items.removeWhere((item) => item.food.id == foodId);
    notifyListeners();
  }

  /// Kosongkan keranjang belanjaan setelah sukses bertransaksi
  void clearCart() {
    _items.clear();
    _deliveryMethod = 'ambil';
    notifyListeners();
  }
}