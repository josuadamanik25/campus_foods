import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'food_model.dart';
import 'cart_provider.dart';

class FirestoreService {
  final CollectionReference _foodCollection =
      FirebaseFirestore.instance.collection('foods');
  final CollectionReference _orderCollection =
      FirebaseFirestore.instance.collection('orders');

  /// 🍱 STREAM KATALOG MENU: Mengambil data menu dari Firebase secara live
  Stream<List<FoodModel>> getFoods() {
    return _foodCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return FoodModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  /// 🚀 PILOT CHECKOUT SYSTEM: Mengirim pesanan baru meniru struktur database Laravel
  /// Fungsi ini akan mengembalikan Document ID dari pesanan yang baru dibuat di Firebase
  Future<String> placeOrder({
    required String customerName,
    required List<CartItem> cartItems,
    required int totalPrice,
    required int estimatedTime,
    required String deliveryMethod,
    required String customLocation,
  }) async {
    // Otomatisasi pembuatan Invoice Number unik berbasis tanggal hari ini (Format: INV-YYYYMMDD-3DigitRandom)
    final DateTime now = DateTime.now();
    final String dateStr = 
        "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}";
    final int randomNum = Random().nextInt(900) + 100;
    final String invoiceNumber = "INV-$dateStr-$randomNum";

    // Konversi penulisan lokasi pengantaran agar sinkron dengan nota pembeli di web
    final String lokasiAntar = (deliveryMethod == 'ambil') 
        ? 'Ambil Sendiri di Kantin' 
        : customLocation;

    // Menyusun struktur data map pembungkus utama (Meniru tabel 'orders' & 'order_items')
    final Map<String, dynamic> orderData = {
      'invoice_number': invoiceNumber,
      'customer_name': customerName,
      'total_price': totalPrice,
      'estimasi_waktu': estimatedTime,
      'lokasi_antar': lokasiAntar,
      'status': 'PENDING', // Status bawaan awal sesuai skema database migration Laravel
      'created_at': FieldValue.serverTimestamp(),
      'items': cartItems.map((item) => {
        'food_name': item.food.name,
        'price': item.food.price,
        'quantity': item.quantity,
        'notes': item.notes, // Menyertakan catatan kustom per hidangan
      }).toList(),
    };

    // Menyimpan data ke koleksi 'orders' di Firebase Firestore
    final DocumentReference docRef = await _orderCollection.add(orderData);
    return docRef.id; 
  }

  /// 🍳 INSTANT TRACKING STREAM: Memantau satu nota pesanan secara live tanpa jeda 5 detik
  Stream<DocumentSnapshot> streamOrderDetails(String orderDocId) {
    return _orderCollection.doc(orderDocId).snapshots();
  }

  /// 📊 HISTORY STREAM: Mengambil riwayat transaksi milik mahasiswa tertentu
  Stream<List<Map<String, dynamic>>> getStudentOrderHistory(String studentName) {
    return _orderCollection
        .where('customer_name', isEqualTo: studentName)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Menyisipkan ID Dokumen Firebase untuk navigasi internal
        return data;
      }).toList();
    });
  }
}