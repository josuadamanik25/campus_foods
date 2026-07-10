import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class CourierScreen extends StatelessWidget {
  // Parameter dinamis untuk menangkap identitas kurir yang berhasil login bypass
  final String courierUid;
  final String courierName;

  const CourierScreen({
    super.key,
    this.courierUid = 'kurir_dummy_id',
    this.courierName = 'Kurir Pengantar',
  });

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final FirebaseAuth auth = FirebaseAuth.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFE6E8E3), // BG Sage Green soft
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A5D4E), // Sage Green Tua
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "PENGANTAR KAMPUS - $courierName", // Menampilkan nama kurir secara dinamis sesuai login
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, size: 20),
            onPressed: () {
              auth.signOut();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
            },
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sub-header Dashboard
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 16, bottom: 8),
              child: Text(
                "Dashboard Tugas Pengantaran",
                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF3A4D3F)),
              ),
            ),

            // 🗂️ STREAM LIST: Mendengarkan status PROCESSING & SHIPPING secara bersamaan
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                // 🔥 FIX: Mengubah kueri agar menangkap status PROCESSING (Siap Ambil) dan SHIPPING (Sedang Diantar)
                stream: firestore.collection('orders').where('status', whereIn: ['PROCESSING', 'SHIPPING']).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text("Terjadi kesalahan sistem."));
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF4A5D4E)));

                  // Filter Cerdas di Sisi Aplikasi:
                  final activeOrders = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final String status = data['status'] ?? '';
                    final String? assignedCourierId = data['courier_uid'];
                    
                    // Kondisi A: Status PROCESSING dan belum diklaim oleh kurir manapun
                    bool isAvailableTask = (status == 'PROCESSING' && assignedCourierId == null);
                    
                    // Kondisi B: Status SHIPPING dan diambil oleh kurir aktif saat ini
                    bool isMyActiveTask = (status == 'SHIPPING' && assignedCourierId == courierUid);

                    return isAvailableTask || isMyActiveTask;
                  }).toList();

                  if (activeOrders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("📦", style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 10),
                          Text(
                            "Belum ada tugas pengantaran",
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: const Color(0xFF3A4D3F)),
                          ),
                          const Text("Menunggu pesanan divalidasi oleh kantin...", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: activeOrders.length,
                    itemBuilder: (context, index) {
                      final docId = activeOrders[index].id;
                      final order = activeOrders[index].data() as Map<String, dynamic>;

                      final String invoice = order['invoice_number'] ?? '-';
                      final String customerName = order['customer_name'] ?? 'User';
                      final String phoneWa = order['customer_wa'] ?? '';
                      final String lokasi = order['lokasi_antar'] ?? '-';
                      final String jabatan = order['customer_jabatan'] ?? 'Mahasiswa';
                      final List<dynamic> items = order['items'] ?? [];
                      final String status = order['status'] ?? 'PROCESSING';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F3EE), // Putih tulang
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info Ringkasan Order
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(color: Color(0xFFD2E0D5), shape: BoxShape.circle),
                                  child: Icon(
                                    status == 'PROCESSING' ? Icons.playlist_add_check_rounded : Icons.delivery_dining, 
                                    color: const Color(0xFF4A5D4E), 
                                    size: 24
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        customerName,
                                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: const Color(0xFF3A4D3F)),
                                      ),
                                      Text(lokasi, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 24, color: Color(0xFFE6E8E3)),

                            // Manifes Nota Ringkas
                            const Text("Order Pemesanan:", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                            const SizedBox(height: 4),
                            Text("No. Invoice : $invoice", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                            ...items.map((item) => Text("Menu Bawaan : ${item['food_name']} (${item['quantity']}x)", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
                            const Text("Status Pembayaran : COMPLETED", style: TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),

                            // INDIKATOR JABATAN
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD2E0D5), 
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFF4A5D4E), width: 1),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.account_circle, size: 36, color: Color(0xFF4A5D4E)),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("Indikator Jabatan", style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.w500)),
                                      Text(
                                        jabatan,
                                        style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w900, color: const Color(0xFF4A5D4E), letterSpacing: 0.5),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 🛠️ LOGIKA TOMBOL DINAMIS YANG DISESUAIKAN BERDASARKAN STATUS FIRESTORE
                            if (status == 'PROCESSING')
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4A5D4E), // Sage Green Tua siap ambil tugas
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.add_shopping_cart_outlined, size: 16, color: Colors.white),
                                  label: Text(
                                    "AMBIL TUGAS PENGANTARAN",
                                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white, letterSpacing: 0.5),
                                  ),
                                  onPressed: () async {
                                    // Kurir mengambil tugas: Menyuntikkan UID & Nama Kurir ke Firestore
                                    await firestore.collection('orders').doc(docId).update({
                                      'courier_uid': courierUid,
                                      'courier_name': courierName,
                                    });

                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("🚀 Tugas Berhasil Kamu Ambil! Menunggu Kantin Menyerahkan Makanan."), 
                                        backgroundColor: Color(0xFF4A5D4E)
                                      ),
                                    );
                                  },
                                ),
                              )
                            else if (status == 'SHIPPING') ...[
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF9E5738), // Terracotta kustom selesai antar
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () async {
                                    // Update Firebase secara live ke status COMPLETED
                                    await firestore.collection('orders').doc(docId).update({
                                      'status': 'COMPLETED',
                                    });

                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Firebase Update: COMPLETED"), 
                                        backgroundColor: Color(0xFF4A5D4E)
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "KONFIRMASI SELESAI DIANTAR",
                                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white, letterSpacing: 0.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // QUICK-ACTION FOR WHATSAPP COMMUNICATION
                              SizedBox(
                                width: double.infinity,
                                height: 44,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(0xFF25D366), 
                                    foregroundColor: Colors.white,
                                    side: BorderSide.none,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.chat, size: 16),
                                  label: Text(
                                    "Hubungi WhatsApp $customerName",
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("📲 Mengalihkan logistik langsung ke WhatsApp +62$phoneWa..."),
                                        backgroundColor: const Color(0xFF4A5D4E),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}