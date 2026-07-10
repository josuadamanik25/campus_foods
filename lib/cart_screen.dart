import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'cart_provider.dart';
import 'checkout_screen.dart'; 

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final List<String> _listGedung = ['A', 'B', 'C', 'D'];
  final List<String> _listLantai = ['1', '2', '3', '4', '5'];
  
  String _selectedGedung = 'A';
  String _selectedLantai = '1';
  String _selectedRuangan = 'A101';
  List<String> _listRuangan = [];

  @override
  void initState() {
    super.initState();
    _updateRuanganOptions();
  }

  void _updateRuanganOptions() {
    List<String> tempRooms = [];
    for (int i = 1; i <= 3; i++) {
      tempRooms.add("$_selectedGedung$_selectedLantai\t0$i");
    }
    setState(() {
      _listRuangan = tempRooms;
      if (!_listRuangan.contains(_selectedRuangan)) {
        _selectedRuangan = _listRuangan.first;
      }
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartProvider>(context, listen: false)
          .updateDeliveryLocation(_selectedGedung, _selectedLantai, _selectedRuangan);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), 
      appBar: AppBar(
        backgroundColor: Colors.amber,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Keranjang Belanja Anda",
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: cart.items.isEmpty
          ? _buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12), 
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFFEF3C7)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      item.food.category.toLowerCase() == 'minuman' ? "🍹" : "🍱",
                                      style: const TextStyle(fontSize: 28),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.food.name,
                                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Rp ${item.food.price}",
                                        style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Subtotal: Rp ${item.food.price * item.quantity}",
                                        style: GoogleFonts.plusJakartaSans(
                                          color: Colors.amber[800],
                                          fontWeight: FontWeight.w800, 
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () {
                                    _showConfirmDeleteDialog(context, item.food.id, item.food.name);
                                  },
                                )
                              ],
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 16), 
                                    child: TextFormField( 
                                      initialValue: item.notes.isNotEmpty ? item.notes : null,
                                      style: const TextStyle(fontSize: 12),
                                      decoration: InputDecoration(
                                        hintText: "✍️ Tambah catatan (contoh: Level 5, es sedikit)",
                                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 11),
                                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        filled: true,
                                        fillColor: const Color(0xFFF8FAFC),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                        ),
                                      ),
                                      onChanged: (text) {
                                        cart.updateNotes(item.food.id, text);
                                      },
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                                      onPressed: () => cart.decreaseQuantity(item.food.id),
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: Colors.amber),
                                      onPressed: () => cart.addToCart(item.food),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Metode Pelayanan", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 14)),
                        const SizedBox(height: 12),
                        
                        // 🔥 KOREKSI VERSI NEW FLUTTER SDK: Mengganti RadioListTile usang dengan Custom Tailwind Border Toggle Card
                        Row(
                          children: [
                            // Opsi 1: Ambil Sendiri
                            Expanded(
                              child: GestureDetector(
                                onTap: () => cart.setDeliveryMethod('ambil'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: cart.deliveryMethod == 'ambil' ? const Color(0xFFFFFBEB) : Colors.white,
                                    border: Border.all(
                                      color: cart.deliveryMethod == 'ambil' ? Colors.amber : const Color(0xFFE2E8F0),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        cart.deliveryMethod == 'ambil' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                        color: cart.deliveryMethod == 'ambil' ? Colors.amber : Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text("Ambil Sendiri", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Opsi 2: Antar Ruangan
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  cart.setDeliveryMethod('antar');
                                  _updateRuanganOptions();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: cart.deliveryMethod == 'antar' ? const Color(0xFFFFFBEB) : Colors.white,
                                    border: Border.all(
                                      color: cart.deliveryMethod == 'antar' ? Colors.amber : const Color(0xFFE2E8F0),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        cart.deliveryMethod == 'antar' ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                                        color: cart.deliveryMethod == 'antar' ? Colors.amber : Colors.grey,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text("Antar Ruangan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (cart.deliveryMethod == 'antar') ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFDE68A))),
                            child: Row(
                              children: [
                                // KOREKSI NEW SDK: Mengubah properti parameter 'value' usang menjadi 'initialValue' pada Dropdown Form
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedGedung,
                                    decoration: const InputDecoration(labelText: 'Gedung', labelStyle: TextStyle(fontSize: 12)),
                                    items: _listGedung.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontSize: 13)))).toList(),
                                    onChanged: (val) {
                                      _selectedGedung = val!;
                                      _updateRuanganOptions();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedLantai,
                                    decoration: const InputDecoration(labelText: 'Lantai', labelStyle: TextStyle(fontSize: 12)),
                                    items: _listLantai.map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 13)))).toList(),
                                    onChanged: (val) {
                                      _selectedLantai = val!;
                                      _updateRuanganOptions();
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedRuangan,
                                    decoration: const InputDecoration(labelText: 'Ruangan', labelStyle: TextStyle(fontSize: 12)),
                                    items: _listRuangan.map((r) => DropdownMenuItem(value: r, child: Text("R. $r", style: const TextStyle(fontSize: 11)))).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedRuangan = val!;
                                      });
                                      cart.updateDeliveryLocation(_selectedGedung, _selectedLantai, _selectedRuangan);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(6)),
                                  child: Text("⏱️ Estimasi Tunggu: ± ${cart.estimatedTime} Menit", style: const TextStyle(color: Colors.amber, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(height: 4),
                                const Text("Total Pembayaran:", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                Text("Rp ${cart.totalPrice}", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 20, color: const Color(0xFF0F172A))), 
                              ],
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                elevation: 2,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                                );
                              },
                              child: Text("Bayar Sekarang", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("🛒", style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text("Keranjang masih kosong nih", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 4),
            const Text("Yuk, balik ke dashboard dan pilih makanan favoritmu!", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () => Navigator.pop(context),
              child: const Text("Lihat Menu Kantin", style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  void _showConfirmDeleteDialog(BuildContext context, String foodId, String foodName) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text("Keluarkan Menu?", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Text("Apakah kamu yakin ingin mengeluarkan \"$foodName\" sepenuhnya dari keranjang belanja?"),
          actions: [
            TextButton(
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.pop(ctx),
            ),
            TextButton(
              child: const Text("Ya, Keluarkan!", style: TextStyle(color: Colors.red)),
              onPressed: () {
                Provider.of<CartProvider>(context, listen: false).removeFromCart(foodId);
                Navigator.pop(ctx);
              },
            ),
          ],
        );
      },
    );
  }
}