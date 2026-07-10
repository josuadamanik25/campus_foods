import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'cart_provider.dart';
import 'firestore_service.dart';
import 'receipt_screen.dart'; 

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isProcessing = false;
  String _buttonText = "Saya Sudah Bayar";
  
  late Future<String> _initOrderFuture;

  @override
  void initState() {
    super.initState();
    final cart = Provider.of<CartProvider>(context, listen: false);
    final String lokasiDetail = "Gedung ${cart.gedung}, Lantai ${cart.lantai}, Ruang ${cart.ruangan}";

    _initOrderFuture = _firestoreService.placeOrder(
      customerName: "Joshua", 
      cartItems: cart.items,
      totalPrice: cart.totalPrice,
      estimatedTime: cart.estimatedTime,
      deliveryMethod: cart.deliveryMethod,
      customLocation: lokasiDetail,
    );
  }

  void _executePaymentConfirmation(String orderDocId) async {
    setState(() {
      _isProcessing = true;
      _buttonText = "⏳ Memproses Konfirmasi...";
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.amber),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Sedang Memproses", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 4),
                  Text("Mengirimkan notifikasi pembayaran ke penjual...", style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    try {
      await Future.delayed(const Duration(seconds: 2));

      await FirebaseFirestore.instance.collection('orders').doc(orderDocId).update({
        'status': 'MENUNGGU_KONFIRMASI',
      });

      if (!mounted) return;
      Navigator.pop(context);

      Provider.of<CartProvider>(context, listen: false).clearCart();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ReceiptScreen(orderId: orderDocId),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); 
      setState(() {
        _isProcessing = false;
        _buttonText = "Saya Sudah Bayar";
      });
      // KOREKSI: Baris pemanggilan .withValues() yang memicu error di laptopmu sudah dihapus total dari blok ini
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal memproses transaksi: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), 
      appBar: AppBar(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Gateway Pembayaran QRIS",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: FutureBuilder<String>(
        future: _initOrderFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Gagal memuat invoice: ${snapshot.error}"));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }

          final String orderId = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 4))
                ],
              ),
              child: Column(
                children: [
                  Text("Pembayaran QRIS", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 18, color: const Color(0xFF1E293B))), 
                  const SizedBox(height: 4),
                  const Text("Gunakan aplikasi m-Banking atau E-Wallet apa saja", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
                  
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xFFCBD5E1))),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Total Tagihan:", style: TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          "Rp ${cart.totalPrice}",
                          style: GoogleFonts.plusJakartaSans(color: Colors.amber[700], fontWeight: FontWeight.w900, fontSize: 24), 
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
                    ),
                    child: Column(
                      children: [
                        Image.network(
                          "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=KantinSatyaTerraBhinneka-$orderId",
                          width: 180,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "NMI: ID102030405060", 
                          style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("1. Scan QR Code di atas menggunakan aplikasi E-Wallet / Bank Anda.", style: TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.5)),
                        SizedBox(height: 4),
                        Text("2. Periksa nama merchant dan pastikan total nominal sesuai.", style: TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.5)),
                        SizedBox(height: 4),
                        Text("3. Masukkan PIN dan selesaikan transaksi di aplikasi Anda.", style: TextStyle(color: Color(0xFF64748B), fontSize: 12, height: 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: const Color(0x80FFC107), 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 2,
                      ),
                      onPressed: _isProcessing ? null : () => _executePaymentConfirmation(orderId),
                      child: Text(_buttonText, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}