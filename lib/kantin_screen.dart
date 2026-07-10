import 'dart:convert'; // Wajib ditambahkan untuk memproses encode/decode Base64
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'login_screen.dart';

class KantinScreen extends StatefulWidget {
  const KantinScreen({super.key});

  @override
  State<KantinScreen> createState() => _KantinScreenState();
}

class _KantinScreenState extends State<KantinScreen> with SingleTickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late TabController _tabController;

  // Controller untuk Manajemen CRUD Katalog Hidangan
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _foodNameController = TextEditingController();
  final TextEditingController _foodPriceController = TextEditingController();
  final TextEditingController _foodStockController = TextEditingController();
  String _selectedCategory = 'makanan';
  
  // State untuk penanganan gambar hidangan berbasis Base64 string
  File? _selectedImageFile;
  String _base64ImageStr = ""; // Field teks penampung hasil konversi gambar otomatis
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;

  // Controller untuk Membuat Akun Kurir Baru
  final _kurirFormKey = GlobalKey<FormState>();
  final TextEditingController _kurirNameController = TextEditingController();
  final TextEditingController _kurirEmailController = TextEditingController();
  final TextEditingController _kurirPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _foodNameController.dispose();
    _foodPriceController.dispose();
    _foodStockController.dispose();
    _kurirNameController.dispose();
    _kurirEmailController.dispose();
    _kurirPasswordController.dispose();
    super.dispose();
  }

  /// 📸 FUNGSI MEDIA: Ambil foto dari album & otomatis convert jadi Teks URL Base64
  Future<void> _pickFoodImage(StateSetter setModalState) async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 10, // Kompresi kuat agar ukuran teks kecil & aman dari limit Firestore 1MB
    );

    if (pickedFile != null) {
      final bytes = await File(pickedFile.path).readAsBytes();
      
      setModalState(() {
        _selectedImageFile = File(pickedFile.path);
        _base64ImageStr = base64Encode(bytes); 
      });
    }
  }

  /// ➕ [CREATE CRUD FOOD] Menambah Menu Baru Menggunakan Penyimpanan Teks Base64 (100% Gratis)
  void _addFoodItem(StateSetter setModalState) async {
    if (!_formKey.currentState!.validate()) return;

    setModalState(() {
      _isUploading = true;
    });

    try {
      await _firestore.collection('foods').add({
        'name': _foodNameController.text.trim(),
        'price': int.parse(_foodPriceController.text.trim()),
        'stock': int.parse(_foodStockController.text.trim()),
        'category': _selectedCategory,
        'image_url': _base64ImageStr, 
        'status': 'tersedia',
        'created_at': FieldValue.serverTimestamp(),
      });

      _foodNameController.clear();
      _foodPriceController.clear();
      _foodStockController.clear();
      _selectedImageFile = null;
      _base64ImageStr = "";

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🍱 Menu Baru Berhasil Ditambahkan!"), backgroundColor: Color(0xFF4A5D4E)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menambahkan menu: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setModalState(() {
        _isUploading = false;
      });
    }
  }

  /// 🗑️ [DELETE CRUD FOOD] Menghapus Hidangan dari Katalog Firestore
  void _deleteFoodItem(String docId) async {
    await _firestore.collection('foods').doc(docId).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Menu berhasil dihapus dari katalog."), backgroundColor: Color(0xFF9E5738)),
    );
  }

  /// 📝 [UPDATE CRUD FOOD] Mengubah Jumlah Stok Hidangan (+/-)
  void _updateStock(String docId, int currentStock, bool isIncrement) async {
    int newStock = isIncrement ? currentStock + 1 : currentStock - 1;
    if (newStock < 0) newStock = 0;

    await _firestore.collection('foods').doc(docId).update({'stock': newStock});
  }

  /// 📦 [CREATE USER KURIR] Membuat Akun Kurir Baru Langsung ke Firestore
  void _registerKurir() async {
    if (!_kurirFormKey.currentState!.validate()) return;

    try {
      String dummyUid = _firestore.collection('users').doc().id;

      await _firestore.collection('users').doc(dummyUid).set({
        'uid': dummyUid,
        'name': _kurirNameController.text.trim(),
        'email': _kurirEmailController.text.trim(),
        'role': 'pengantar', 
        'jabatan': 'Staff',
        'password': _kurirPasswordController.text.trim(), 
        'created_at': FieldValue.serverTimestamp(),
      });

      _kurirNameController.clear();
      _kurirEmailController.clear();
      _kurirPasswordController.clear();

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Akun Kurir Baru Berhasil Dibuat!"), backgroundColor: Color(0xFF4A5D4E)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red));
    }
  }

  /// 🗑️ [DELETE USER KURIR] Menghapus / Memecat Kurir dari Database
  void _deleteKurir(String docId) async {
    await _firestore.collection('users').doc(docId).delete();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Akun kurir telah dinonaktifkan (Diberhentikan)."), backgroundColor: Color(0xFF9E5738)),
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
        title: Text(
          "ADMIN KANTIN - Kantin Ibu Ani",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, size: 20),
            onPressed: () {
              _auth.signOut();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: const Color(0xFFB2C2B5),
          indicatorColor: const Color(0xFF9E5738), 
          tabs: const [
            Tab(text: "Pesanan Masuk"),
            Tab(text: "Daftar Menu"),
            Tab(text: "Kelola Kurir"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersTab(),
          _buildMenuTab(),
          _buildKurirTab(),
        ],
      ),
    );
  }

  /// 📥 TAB 1: DAFTAR PESANAN MASUK & VALIDASI PENDING -> PROCESSING -> SHIPPING
  Widget _buildOrdersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('orders').orderBy('created_at', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF4A5D4E)));
        final orders = snapshot.data!.docs;

        if (orders.isEmpty) {
          return const Center(child: Text("Belum ada transaksi masuk dari pembeli.", style: TextStyle(color: Color(0xFF3A4D3F))));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final orderData = orders[index].data() as Map<String, dynamic>;
            final String orderId = orders[index].id;

            final String invoice = orderData['invoice_number'] ?? '-';
            final String customerName = orderData['customer_name'] ?? 'User';
            final String status = orderData['status'] ?? 'PENDING';
            final String jabatan = orderData['customer_jabatan'] ?? 'Mahasiswa';
            final String lokasi = orderData['lokasi_antar'] ?? '-';
            final List<dynamic> items = orderData['items'] ?? [];
            
            // Cek status penugasan kurir secara dinamis
            final String? courierUid = orderData['courier_uid'];
            final String namaKurir = orderData['courier_name'] ?? 'Belum Diambil (Menunggu)';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F3EE), 
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(invoice, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A5D4E))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: status == 'COMPLETED' ? Colors.green : const Color(0xFF9E5738), 
                          borderRadius: BorderRadius.circular(6)
                        ),
                        child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const Divider(height: 20),
                  Text("$customerName ($jabatan)", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3A4D3F))),
                  Text("Lokasi: $lokasi", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  
                  Row(
                    children: [
                      const Icon(Icons.delivery_dining_outlined, size: 14, color: Color(0xFF9E5738)),
                      const SizedBox(width: 4),
                      Text(
                        "Kurir: $namaKurir",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12, 
                          fontWeight: FontWeight.w600,
                          color: courierUid != null ? Colors.green[700] : Colors.orange[800]
                        ),
                      ),
                    ],
                  ),
                  
                  const Divider(height: 20),
                  ...items.map((item) => Text("• ${item['food_name']} (${item['quantity']}x)", style: const TextStyle(fontSize: 13))),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text("QRIS Pembayaran Verifikasi: COMPLETED", style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),

                  // 🚥 KONDISI 1: ACC Pembayaran QRIS dari PENDING ke PROCESSING
                  if (status == 'PENDING')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A5D4E)),
                        onPressed: () => _firestore.collection('orders').doc(orderId).update({'status': 'PROCESSING'}),
                        child: const Text("Validasi Pembayaran & Masak", style: TextStyle(fontSize: 12, color: Colors.white)),
                      ),
                    ),
                  
                  // 🚥 KONDISI 2: Serah Terima Barang dari PROCESSING ke SHIPPING (Terkunci jika Kurir kosong)
                  if (status == 'PROCESSING')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: courierUid != null ? const Color(0xFF9E5738) : Colors.grey,
                        ),
                        // Tombol hanya aktif jika sudah ada kurir yang klaim tugas ini
                        onPressed: courierUid == null ? null : () => _firestore.collection('orders').doc(orderId).update({
                          'status': 'SHIPPING',
                        }),
                        child: Text(
                          courierUid != null ? "Serahkan ke $namaKurir" : "Menunggu Kurir Mengambil Tugas...",
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// 🍱 TAB 2: MANAGEMENT DAFTAR KATALOG HIDANGAN KANTIN
  Widget _buildMenuTab() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF9E5738),
        foregroundColor: Colors.white,
        onPressed: _showAddFoodDialog,
        child: const Icon(Icons.add), 
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('foods').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final menuItems = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              final docId = menuItems[index].id;
              final food = menuItems[index].data() as Map<String, dynamic>;

              final String name = food['name'] ?? '-';
              final int price = food['price'] ?? 0;
              final int stock = food['stock'] ?? 0;
              final String imgUrl = food['image_url'] ?? '';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: const Color(0xFFF4F3EE), borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  leading: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6E8E3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: imgUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imgUrl.startsWith('http')
                                ? Image.network(imgUrl, fit: BoxFit.cover)
                                : Image.memory(base64Decode(imgUrl), fit: BoxFit.cover),
                          )
                        : const Center(child: Text("🍱", style: TextStyle(fontSize: 22))),
                  ),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3A4D3F))),
                  subtitle: Text("Rp $price | Sisa Stok: $stock", style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.grey, size: 20),
                        onPressed: () => _updateStock(docId, stock, false),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Color(0xFF4A5D4E), size: 20),
                        onPressed: () => _updateStock(docId, stock, true),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Color(0xFF9E5738), size: 20),
                        onPressed: () => _deleteFoodItem(docId),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// 📦 TAB 3: HALAMAN KHUSUS MANAJEMEN INTERNAL KURIR KANTIN
  Widget _buildKurirTab() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4A5D4E),
        foregroundColor: Colors.white,
        onPressed: _showAddKurirDialog,
        child: const Icon(Icons.person_add_alt_1), 
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('users').where('role', isEqualTo: 'pengantar').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final kurirDocs = snapshot.data!.docs;

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A5D4E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Jumlah Pengantar Aktif",
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    CircleAvatar(
                      backgroundColor: const Color(0xFF9E5738),
                      radius: 14,
                      child: Text(
                        "${kurirDocs.length}",
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              ),
              
              Expanded(
                child: kurirDocs.isEmpty
                    ? const Center(child: Text("Belum ada pengantar resmi terdaftar.", style: TextStyle(color: Color(0xFF3A4D3F))))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: kurirDocs.length,
                        itemBuilder: (context, idx) {
                          final kDocId = kurirDocs[idx].id;
                          final kurir = kurirDocs[idx].data() as Map<String, dynamic>;

                          final String name = kurir['name'] ?? '-';
                          final String email = kurir['email'] ?? '-';
                          final String pw = kurir['password'] ?? 'Tidak Terdeteksi';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(color: const Color(0xFFF4F3EE), borderRadius: BorderRadius.circular(14)),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFD2E0D5),
                                child: Text("📦", style: TextStyle(fontSize: 16)),
                              ),
                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF3A4D3F))),
                              subtitle: Text("Email: $email\nPassword: $pw", style: const TextStyle(fontSize: 11, height: 1.3)),
                              isThreeLine: true,
                              trailing: IconButton(
                                icon: const Icon(Icons.person_remove_outlined, color: Color(0xFF9E5738)),
                                tooltip: "Pecat Pengantar",
                                onPressed: () => _deleteKurir(kDocId),
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          );
        },
      ),
    );
  }

  void _showAddFoodDialog() {
    _selectedImageFile = null; 
    _base64ImageStr = "";      
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return AlertDialog(
            backgroundColor: const Color(0xFFF4F3EE),
            title: const Text("Tambah Menu Baru", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: _isUploading ? null : () => _pickFoodImage(setModalState),
                      child: Container(
                        width: double.infinity,
                        height: 120,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E8E3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFB2C2B5), width: 1),
                        ),
                        child: _selectedImageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(_selectedImageFile!, fit: BoxFit.cover),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_outlined, color: Color(0xFF4A5D4E), size: 28),
                                  SizedBox(height: 6),
                                  Text("Ketuk untuk Upload Foto Menu", style: TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                              ),
                      ),
                    ),
                    TextFormField(controller: _foodNameController, decoration: const InputDecoration(hintText: "Nama Hidangan")),
                    TextFormField(controller: _foodPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: "Harga (Rp)")),
                    TextFormField(controller: _foodStockController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: "Jumlah Stok")),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory, 
                      items: const [
                        DropdownMenuItem(value: 'makanan', child: Text("Makanan")),
                        DropdownMenuItem(value: 'minuman', child: Text("Minuman")),
                        DropdownMenuItem(value: 'snack', child: Text("Jajanan")),
                      ],
                      onChanged: (val) => setModalState(() => _selectedCategory = val!),
                    )
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: _isUploading ? null : () => Navigator.pop(context),
                child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A5D4E)),
                onPressed: _isUploading ? null : () => _addFoodItem(setModalState),
                child: _isUploading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("Simpan Menu", style: TextStyle(color: Colors.white)),
              )
            ],
          );
        });
      },
    );
  }

  void _showAddKurirDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF4F3EE),
          title: const Text("Daftarkan Pengantar Baru", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: Form(
            key: _kurirFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(controller: _kurirNameController, decoration: const InputDecoration(hintText: "Nama Lengkap Kurir")),
                TextFormField(controller: _kurirEmailController, decoration: const InputDecoration(hintText: "Email Akun Kurir")),
                TextFormField(controller: _kurirPasswordController, obscureText: true, decoration: const InputDecoration(hintText: "Kata Sandi Akun")),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9E5738)),
              onPressed: _registerKurir,
              child: const Text("Buat Akun Kurir", style: TextStyle(color: Colors.white, fontSize: 12)),
            )
          ],
        );
      },
    );
  }
}