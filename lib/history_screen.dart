import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const Color amber600 = Color(0xFFD97706);
  static const Color amber50 = Color(0xFFFFFBEB);
  static const Color amber100 = Color(0xFFFEF3C7);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate900 = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    // Data dummy untuk riwayat transaksi
    final List<Map<String, dynamic>> history = [
      {
        'invoice': 'INV-001-0707',
        'date': '07 Jul 2026, 18:30 WIB',
        'status': 'SELESAI',
        'total': 50000,
        'items': [
          {'name': 'Nasi Goreng', 'qty': 2},
          {'name': 'Es Teh Manis', 'qty': 1},
        ],
      },
      {
        'invoice': 'INV-002-0706',
        'date': '06 Jul 2026, 12:10 WIB',
        'status': 'DIPROSES',
        'total': 25000,
        'items': [
          {'name': 'Mie Goreng', 'qty': 1},
          {'name': 'Kentang Goreng', 'qty': 1},
        ],
      },
    ];

    return Scaffold(
      backgroundColor: slate50,
      appBar: AppBar(
        title: const Text('Riwayat Pesanan Anda'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
      ),
      body: history.isEmpty
          ? Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 42),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🍽️', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 14),
                    Text(
                      'Belum Ada Riwayat Pesanan',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: slate900, fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Daftar transaksi pesanan Anda di kantin.',
                  style: TextStyle(color: slate500, fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                for (final order in history) buildOrderCard(order),
              ],
            ),
    );
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    final String status = order['status'];
    final bool selesai = status == 'SELESAI';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: amber100),
        boxShadow: const [
          BoxShadow(color: Color(0x08000000), blurRadius: 14, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order['invoice'], style: const TextStyle(color: slate900, fontSize: 14, fontWeight: FontWeight.w900)),
                  Text(order['date'], style: const TextStyle(color: slate400, fontSize: 12)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: selesai ? Colors.green.shade50 : amber50,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: selesai ? Colors.green.shade100 : amber100),
                ),
                child: Text(status, style: TextStyle(color: selesai ? Colors.green.shade700 : amber600, fontSize: 11, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const Divider(height: 24),
          for (final item in order['items'])
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('🍽️ ${item['name']}', style: const TextStyle(color: slate900, fontWeight: FontWeight.w600)),
                  Text('x${item['qty']}', style: const TextStyle(color: slate500, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Bayar', style: TextStyle(color: slate400, fontWeight: FontWeight.bold)),
              Text('Rp ${order['total']}', style: const TextStyle(color: amber600, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}