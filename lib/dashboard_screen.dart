import 'dart:convert'; // Wajib ditambahkan untuk memproses dekode Base64 gambar
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  // Tambahkan parameter constructor untuk menangkap UID dari login bypass
  final String customerUid;

  const DashboardScreen({super.key, required this.customerUid});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _activeCategory = 'Makanan'; // Default filter kategori

  // 🛒 Manajemen State Keranjang Lokal Pembeli (docId -> data item)
  final Map<String, Map<String, dynamic>> _cart = {};

  // Controller Form Checkout Lokasi Pengantaran Instan
  final _checkoutFormKey = GlobalKey<FormState>();
  final TextEditingController _gedungController = TextEditingController();
  final TextEditingController _lantaiController = TextEditingController();
  final TextEditingController _ruanganController = TextEditingController();

  /// Fungsi pintas untuk Logout akun pembeli
  void _handleLogout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
  }

  /// 🛒 Fungsi menghitung total nominal belanjaan di keranjang
  int _calculateTotalBill() {
    return _cart.values.fold(0, (total, item) => total + ((item['price'] as int) * (item['quantity'] as int)));
  }

  /// 📑 MODAL DIALOG CHECKOUT LENGKAP: Menampilkan Profil Akun & Form Lokasi
  void _showCheckoutDialog() async {
    // Mengubah pencarian dokumen agar membaca widget.customerUid secara dinamis
    DocumentSnapshot userDoc = await _firestore.collection('users').doc(widget.customerUid).get();
    
    // Menyuntikkan pengaman asinkron agar BuildContext tidak diakses jika widget sudah tidak aktif
    if (!mounted) return; 

    if (!userDoc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data profil pengguna tidak ditemukan di Firestore."), backgroundColor: Colors.red),
      );
      return;
    }
    
    final userData = userDoc.data() as Map<String, dynamic>;
    final String customerName = userData['name'] ?? 'User';
    final String customerJabatan = userData['jabatan'] ?? 'Mahasiswa';
    final String customerWa = userData['phone_wa'] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF4F3EE),
          title: Text(
            "Konfirmasi Pemesanan Menu",
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF3A4D3F)),
          ),
          content: Form(
            key: _checkoutFormKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 👤 TAMPILAN PROFIL USER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD2E0D5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF4A5D4E), width: 1),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_circle, color: Color(0xFF4A5D4E), size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "$customerJabatan - $customerName",
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.bold, 
                              fontSize: 13, 
                              color: const Color(0xFF3A4D3F)
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 📊 RINGKASAN DATA PEMBAYARAN
                  const Text("Total Tagihan Belanja:", style: TextStyle(fontSize: 11, color: Colors.grey)),
                  Text(
                    "Rp ${_calculateTotalBill()}",
                    style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF9E5738)),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Silakan isi alamat posisi kelas Anda sekarang untuk mempermudah instruksi pengantaran kurir:",
                    style: TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  // 🏢 FORM INPUT DETAIL TEMPAT DINAMIS
                  TextFormField(
                    controller: _gedungController,
                    decoration: const InputDecoration(hintText: "Nama Gedung Kampus (Contoh: Gedung A / ICT)"),
                    validator: (val) => val!.isEmpty ? "Gedung wajib diisi" : null,
                  ),
                  TextFormField(
                    controller: _lantaiController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(hintText: "Posisi Lantai Berapa (Contoh: 3)"),
                    validator: (val) => val!.isEmpty ? "Lantai wajib diisi" : null,
                  ),
                  TextFormField(
                    controller: _ruanganController,
                    decoration: const InputDecoration(hintText: "Nama Ruangan Kelas (Contoh: R.302)"),
                    validator: (val) => val!.isEmpty ? "Ruangan wajib diisi" : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A5D4E)),
              onPressed: () async {
                if (!_checkoutFormKey.currentState!.validate()) return;

                List<Map<String, dynamic>> orderItems = _cart.values.map((item) {
                  return {
                    'food_name': item['food_name'],
                    'quantity': item['quantity'],
                  };
                }).toList();

                String invNumber = "INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}";
                String lokasiLengkap = "Gedung ${_gedungController.text.trim()}, Lantai ${_lantaiController.text.trim()}, Ruangan ${_ruanganController.text.trim()}";

                await _firestore.collection('orders').add({
                  'invoice_number': invNumber,
                  'customer_uid': widget.customerUid, 
                  'customer_name': customerName,
                  'customer_jabatan': customerJabatan,
                  'customer_wa': customerWa,
                  'lokasi_antar': lokasiLengkap,
                  'items': orderItems,
                  'status': 'PENDING', 
                  'courier_name': 'Belum Diambil (Menunggu)',
                  'courier_uid': null,
                  'created_at': FieldValue.serverTimestamp(),
                });

                _gedungController.clear();
                _lantaiController.clear();
                _ruanganController.clear();
                setState(() {
                  _cart.clear();
                });

                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("🍱 Pesanan sukses dikirim! Menunggu konfirmasi instruksi masuk oleh Admin Kantin."),
                    backgroundColor: Color(0xFF4A5D4E),
                  ),
                );
              },
              child: const Text("Kirim Pesanan ke Kantin", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6E8E3), 
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A5D4E), 
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "CAMPUSFOODS",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, size: 20),
            onPressed: _handleLogout,
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 14),

            // 1. KATEGORI KOTAK BULAT ESTETIS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildCategoryButton(title: "Makanan", emoji: "🍛"),
                  const SizedBox(width: 10),
                  _buildCategoryButton(title: "Minuman", emoji: "🍹"),
                  const SizedBox(width: 10),
                  _buildCategoryButton(title: "Jajanan", emoji: "🍿"),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. GRID ETALASE KATALOG HIDANGAN
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('foods').where('category', isEqualTo: _activeCategory.toLowerCase()).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text("Gagal memuat katalog makanan."));
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF4A5D4E)));

                  final foodDocs = snapshot.data!.docs;

                  if (foodDocs.isEmpty) {
                    return Center(
                      child: Text(
                        "Menu $_activeCategory sedang kosong hari ini.",
                        style: const TextStyle(color: Color(0xFF3A4D3F), fontSize: 13),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: foodDocs.length,
                    itemBuilder: (context, index) {
                      final String docId = foodDocs[index].id;
                      final food = foodDocs[index].data() as Map<String, dynamic>;
                      
                      final String foodName = food['name'] ?? 'Menu';
                      final int price = food['price'] ?? 0;
                      final int stock = food['stock'] ?? 0;
                      final String imgUrl = food['image_url'] ?? '';

                      final int qtyInCart = _cart[docId]?['quantity'] ?? 0;

                      return Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F3EE),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFD2E0D5),
                                  borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                                ),
                                child: imgUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                                        child: imgUrl.startsWith('http')
                                            ? Image.network(imgUrl, fit: BoxFit.cover)
                                            : Image.memory(base64Decode(imgUrl), fit: BoxFit.cover),
                                      )
                                    : Center(
                                        child: Text(
                                          _activeCategory == 'Makanan' ? "🍛" : _activeCategory == 'Minuman' ? "🍹" : "🍿", 
                                          style: const TextStyle(fontSize: 42),
                                        ),
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    foodName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF3A4D3F)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text("Rp $price", style: const TextStyle(fontSize: 12, color: Color(0xFF9E5738), fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 6),
                                  
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(color: const Color(0xFF4A5D4E), borderRadius: BorderRadius.circular(6)),
                                        child: Text("Stok: $stock", style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                      ),
                                      
                                      Row(
                                        children: [
                                          if (qtyInCart > 0) ...[
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  if (_cart[docId]!['quantity'] > 1) {
                                                    _cart[docId]!['quantity']--;
                                                  } else {
                                                    _cart.remove(docId);
                                                  }
                                                });
                                              },
                                              child: const Icon(Icons.remove_circle, color: Color(0xFF9E5738), size: 20),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 4),
                                              child: Text("$qtyInCart", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            ),
                                          ],
                                          GestureDetector(
                                            onTap: () {
                                              if (qtyInCart >= stock) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text("Stok hidangan kantin habis!"), backgroundColor: Colors.orange),
                                                );
                                                return;
                                              }
                                              setState(() {
                                                if (_cart.containsKey(docId)) {
                                                  _cart[docId]!['quantity']++;
                                                } else {
                                                  _cart[docId] = {
                                                    'food_name': foodName,
                                                    'price': price,
                                                    'quantity': 1,
                                                  };
                                                }
                                              });
                                            },
                                            child: const Icon(Icons.add_box, color: Color(0xFF9E5738), size: 22),
                                          ),
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 3. FLOATING PANEL: LIVE TRACKING STATUS TRANSPARAN
            StreamBuilder<QuerySnapshot>(
              // 🔥 FIX 1: Menghapus .orderBy() untuk menghindari error tuntutan Composite Index Firestore
              stream: _firestore.collection('orders').where('customer_uid', isEqualTo: widget.customerUid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const SizedBox();
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const SizedBox();
                
                // 🔥 FIX 2: Melakukan pengurutan manual berdasarkan waktu di sisi aplikasi (Client-Side Sorting)
                final orderDocs = snapshot.data!.docs;
                orderDocs.sort((a, b) {
                  final aTime = (a.data() as Map<String, dynamic>)['created_at'] as Timestamp?;
                  final bTime = (b.data() as Map<String, dynamic>)['created_at'] as Timestamp?;
                  if (aTime == null) return 1;
                  if (bTime == null) return -1;
                  return bTime.compareTo(aTime); // Mengurutkan dari yang terbaru
                });

                final latestOrder = orderDocs.first.data() as Map<String, dynamic>;
                final String status = latestOrder['status'] ?? 'PENDING';

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F3EE),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Live Tracking Status Pesanan",
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF4A5D4E)),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildTrackingStep(label: "Pending", isActive: true),
                          _buildTrackingLine(isPassed: status != 'PENDING'),
                          _buildTrackingStep(label: "Masak", isActive: status == 'PROCESSING' || status == 'SHIPPING' || status == 'COMPLETED'),
                          _buildTrackingLine(isPassed: status == 'SHIPPING' || status == 'COMPLETED'),
                          _buildTrackingStep(label: "Kirim", isActive: status == 'SHIPPING' || status == 'COMPLETED'),
                          _buildTrackingLine(isPassed: status == 'COMPLETED'),
                          _buildTrackingStep(label: "Selesai", isActive: status == 'COMPLETED', isDoneIcon: true),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),

            // 4. DYNAMIC BUTTON PANEL: SCAN QRIS VS BAYAR SEKARANG
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _cart.isEmpty ? Colors.grey[400] : const Color(0xFF9E5738), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.shopping_bag_outlined, size: 18, color: Colors.white),
                  label: Text(
                    _cart.isEmpty ? "Scan QRIS (Keranjang Kosong)" : "Bayar Sekarang (Rp ${_calculateTotalBill()})", 
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                  ),
                  onPressed: _cart.isEmpty ? null : () => _showCheckoutDialog(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton({required String title, required String emoji}) {
    final bool isSelected = _activeCategory == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeCategory = title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFD2E0D5) : const Color(0xFFF4F3EE),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isSelected ? const Color(0xFF4A5D4E) : Colors.transparent, width: 1.5),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 4),
              Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFF3A4D3F))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackingStep({required String label, required bool isActive, bool isDoneIcon = false}) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF4A5D4E) : Colors.grey[300],
            // 🔥 FIX 3: Menambahkan BoxShape.circle agar indikator titik berwujud bulat sempurna
            shape: BoxShape.circle, 
          ),
          child: Icon(isDoneIcon ? Icons.check : Icons.circle, size: 10, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 9, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, color: isActive ? const Color(0xFF3A4D3F) : Colors.grey)),
      ],
    );
  }

  Widget _buildTrackingLine({required bool isPassed}) {
    return Expanded(
      child: Container(
        height: 2,
        color: isPassed ? const Color(0xFF4A5D4E) : Colors.grey[300],
        margin: const EdgeInsets.only(bottom: 12),
      ),
    );
  }
}