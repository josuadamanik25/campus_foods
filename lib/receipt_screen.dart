import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_service.dart';

class ReceiptScreen extends StatelessWidget {
  final String orderId;

  const ReceiptScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // bg-gray-100
      appBar: AppBar(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Amankan user agar tidak back manual ke QRIS
        title: Text(
          "Nota Pembayaran Digital",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestoreService.streamOrderDetails(orderId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          // Ekstraksi data Map utama dari dokumen transaksi Firestore
          final orderData = snapshot.data!.data() as Map<String, dynamic>;
          
          final String invoiceNumber = orderData['invoice_number'] ?? '-';
          final String customerName = orderData['customer_name'] ?? '-';
          final int totalPrice = orderData['total_price'] ?? 0;
          final int estimasiWaktu = orderData['estimasi_waktu'] ?? 5;
          final String lokasiAntar = orderData['lokasi_antar'] ?? '';
          final String status = (orderData['status'] ?? 'PENDING').toString().toUpperCase();
          final List<dynamic> items = orderData['items'] ?? [];

          // Logika Pemetaan Teks & Desain Badge Khas Laravel Versi Kamu
          final bool isDelivery = !lokasiAntar.toLowerCase().contains('ambil') && 
                                  !lokasiAntar.toLowerCase().contains('pick') && 
                                  !lokasiAntar.toLowerCase().contains('stan');

          final Map<String, String> statusMap = {
            'PENDING': 'BELUM BAYAR',
            'MENUNGGU_KONFIRMASI': 'MENUNGGU KONFIRMASI KASIR',
            'PAID': 'LUNAS',
            'PROCESSING': 'SEDANG DIMASAK',
            'READY': isDelivery ? 'SIAP DIANTAR' : 'SIAP DIAMBIL',
            'SHIPPING': 'DALAM PENGIRIMAN',
            'COMPLETED': 'SELESAI',
            'CANCELLED': 'BATAL / REFUND',
          };
          final String statusIndo = statusMap[status] ?? status;

          // Pemetaan Warna Badge Status
          Color badgeBg = Colors.grey[100]!;
          Color badgeText = Colors.grey[700]!;
          if (status == 'PENDING' || status == 'MENUNGGU_KONFIRMASI') {
            badgeBg = const Color(0xFFFEF3C7); badgeText = const Color(0xFFB45309);
          } else if (status == 'PAID' || status == 'SHIPPING') {
            badgeBg = const Color(0xFFE0F2FE); badgeText = const Color(0xFF0369A1);
          } else if (status == 'PROCESSING') {
            badgeBg = const Color(0xFFFFEDD5); badgeText = const Color(0xFFC2410C);
          } else if (status == 'READY') {
            badgeBg = const Color(0xFFCCFBF1); badgeText = const Color(0xFF0F766E);
          } else if (status == 'COMPLETED') {
            badgeBg = const Color(0xFFD1FAE5); badgeText = const Color(0xFF047857);
          } else if (status == 'CANCELLED') {
            badgeBg = const Color(0xFFFEE2E2); badgeText = const Color(0xFFB91C1C);
          }

          // 🍳 LOGIKA ARUS GARIS STEPPER PROGRESS
          double progressPercentage = 0.0;
          bool stepCook = false;
          bool stepRoute = false;
          bool stepDone = false;

          if (status == 'PROCESSING' || status == 'PAID') {
            progressPercentage = 0.2;
            stepCook = true;
          } else if (status == 'READY' || status == 'SHIPPING') {
            progressPercentage = 0.6;
            stepCook = true;
            stepRoute = true;
          } else if (status == 'COMPLETED') {
            progressPercentage = 1.0;
            stepCook = true;
            stepRoute = true;
            stepDone = true;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 1. Bagian Atas Nota Kepala Struk Tradisional
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Text("KANTIN", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 2)), // KOREKSI: black diganti w900
                      const SizedBox(height: 2),
                      const Text("Universitas Satya Terra Bhinneka", style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(invoiceNumber, style: const TextStyle(fontFamily: 'monospace', color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // 2. 🔥 Visual Stepper Progress Live (Tiruan Sempurna Grafik Web)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  color: const Color(0xFFF8FAFC), // bg-gray-50
                  child: Column(
                    children: [
                      Text(
                        "STATUS ${isDelivery ? 'PENGANTARAN' : 'PENGAMBILAN'}",
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1),
                      ),
                      const SizedBox(height: 16),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Garis Dasar Abu-Abu
                          Container(width: double.infinity, height: 4, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(2))),
                          // Garis Warna Progress Dinamis Bergerak
                          Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: progressPercentage,
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Colors.purple, Colors.teal]),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                          // Ikon Bulat Indikator Tahapan Kerja
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStepCircle("🍳", "Dimasak", stepCook),
                              _buildStepCircle(isDelivery ? "🏃" : "🛍️", isDelivery ? "Diantar" : "Siap Ambil", stepRoute),
                              _buildStepCircle("✔️", "Selesai", stepDone),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                ),

                // 3. Rincian Metadata Transaksi Pelanggan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Column(
                    children: [
                      _buildRowDetail("Nama Pelanggan:", customerName, isBoldValue: true),
                      _buildRowDetail("Metode Pelayanan:", isDelivery ? "Antar ke Ruangan" : "Ambil Sendiri di Kantin", valueColor: isDelivery ? Colors.amber[800] : Colors.purple),
                      if (isDelivery) _buildRowDetail("Lokasi Pengantaran:", lokasiAntar),
                      _buildRowDetailWidget(
                        "Status Pesanan:",
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeBg, 
                            borderRadius: BorderRadius.circular(20), 
                            border: Border.all(color: badgeText.withAlpha(76)), // KOREKSI: withOpacity usang diganti ke .withAlpha()
                          ),
                          child: Text(statusIndo, style: TextStyle(color: badgeText, fontSize: 10, fontWeight: FontWeight.w900)), // KOREKSI: black diganti w900
                        ),
                      ),
                      _buildRowDetail("Estimasi Selesai:", "🕛 ± $estimasiWaktu Menit", valueColor: Colors.amber[800]),
                    ],
                  ),
                ),

                // 4. Panel Detail Menu & Catatan Kustom (Array Items)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE2E8F0), width: 1)), // KOREKSI: BorderStyle.dashed error diganti ke solid tipis slate-200
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Detail Menu", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1)),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, idx) {
                          final item = items[idx];
                          final String name = item['food_name'] ?? '';
                          final int price = item['price'] ?? 0;
                          final int qty = item['quantity'] ?? 1;
                          final String note = item['notes'] ?? '';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                          Text("$qty x Rp $price", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    Text("Rp ${price * qty}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  ],
                                ),
                                if (note.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFEF3C7))),
                                    child: Text('Catatan: "$note"', style: const TextStyle(color: Color(0xFFB45309), fontSize: 11, fontWeight: FontWeight.w500)),
                                  )
                                ]
                              ],
                            ),
                          );
                        },
                      )
                    ],
                  ),
                ),

                // 5. Bagian Total Akhir & Tombol Konfirmasi Selesai / Dashboard
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Belanja:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
                          Text("Rp $totalPrice", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.amber[700])), // KOREKSI: black diganti w900
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 🔥 TOMBOL DINAMIS: Konfirmasi Pesanan Sampai (Hanya muncul jika status READY atau SHIPPING)
                      if (status == 'READY' || status == 'SHIPPING') ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF059669), // bg-emerald-600
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () async {
                              await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
                                'status': 'COMPLETED',
                              });
                            },
                            child: Text(
                              isDelivery ? "✅ PESANAN SUDAH SAYA TERIMA" : "✅ PESANAN SUDAH SAYA AMBIL",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 0.5),
                            ),
                          ),
                        )
                      ],

                      // Tombol Kembali ke Dashboard
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E293B), // bg-zinc-800
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          child: const Text("Kembali ke Dashboard Utama", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  /// Helper Widget Komponen Pembuat Lingkaran Tahapan Stepper
  Widget _buildStepCircle(String emoji, String title, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFD1FAE5) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: isActive ? const Color(0xFF10B981) : Colors.grey[300]!, width: 2),
            boxShadow: isActive ? const [BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2))] : null, // KOREKSI: black.withOpacity usang diganti ke Hex transparan langsung
          ),
          child: Center(child: Text(emoji, style: TextStyle(fontSize: 16, color: isActive ? null : Colors.grey))),
        ),
        const SizedBox(height: 6),
        Text(title, style: TextStyle(fontSize: 11, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, color: isActive ? const Color(0xFF047857) : Colors.grey)),
      ],
    );
  }

  /// Helper baris teks detail nota biasa
  Widget _buildRowDetail(String label, String value, {bool isBoldValue = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Text(value, style: TextStyle(fontWeight: isBoldValue ? FontWeight.bold : FontWeight.w600, fontSize: 13, color: valueColor ?? const Color(0xFF334155))),
        ],
      ),
    );
  }

  /// Helper baris teks detail khusus widget custom (seperti badge status)
  Widget _buildRowDetailWidget(String label, Widget childWidget) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          childWidget,
        ],
      ),
    );
  }
}