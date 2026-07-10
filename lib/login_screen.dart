import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import 'kantin_screen.dart';
import 'courier_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscureText = true;

  /// 🔑 FUNGSI LOGIN OTOMATIS: Mendeteksi Peran & Nama Akun Langsung dari Firestore
  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 🚥 JALUR BYPASS SATU PINTU: Mencari data kecocokan kustom langsung di Firestore
      QuerySnapshot userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: _emailController.text.trim())
          .where('password', isEqualTo: _passwordController.text.trim())
          .get();

      // Jika query kosong, berarti kombinasi email dan password salah atau tidak terdaftar
      if (userQuery.docs.isEmpty) {
        throw Exception("Email atau kata sandi salah!");
      }

      // Ambil dokumen pertama yang cocok
      final userData = userQuery.docs.first.data() as Map<String, dynamic>;
      final String role = userData['role'] ?? '';
      final String name = userData['name'] ?? 'Pengguna';

      if (!mounted) return;

      // 🔀 PENGALIHAN OTOMATIS & SAPAAN SELAMAT DATANG SESUAI ROLE
      if (role == 'mahasiswa') {
        // 🔥 FIX BYPASS AUTH: Sekarang otomatis mengirimkan ID Dokumen Firestore ke DashboardScreen
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(
            builder: (context) => DashboardScreen(customerUid: userQuery.docs.first.id),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🎉 Selamat datang Pembeli, $name!"),
            backgroundColor: const Color(0xFF4A5D4E),
          ),
        );
      } else if (role == 'kantin') {
        // Alihkan ke halaman Admin Kantin
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const KantinScreen()));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("🍳 Selamat datang Admin Kantin, $name!"),
            backgroundColor: const Color(0xFF4A5D4E),
          ),
        );
      } else if (role == 'pengantar') {
        // 🚀 Sinkronisasi Dinamis: Mengirim data UID dan Nama Kurir yang login ke CourierScreen
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(
            builder: (context) => CourierScreen(
              courierUid: userQuery.docs.first.id, 
              courierName: name,
            ),
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("📦 Selamat datang Pengantar Kampus, $name!"),
            backgroundColor: const Color(0xFF4A5D4E),
          ),
        );
      } else {
        throw Exception("Hak akses peran tidak dikenali oleh sistem.");
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")), 
          backgroundColor: const Color(0xFF9E5738),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6E8E3), 
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: Color(0xFFF4F3EE), shape: BoxShape.circle),
                    child: const Text("🍱", style: TextStyle(fontSize: 38)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "CampusFoods",
                    style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF3A4D3F), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 20),
                  
                  // Card Form Input Login
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F3EE), 
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Masuk ke CampusFoods",
                          style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF3A4D3F)),
                        ),
                        const SizedBox(height: 16),
                        
                        // Input Email / Username
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            hintText: "Email / Nama Pengguna",
                            filled: true,
                            fillColor: const Color(0xFFE6E8E3).withValues(alpha: 0.5), 
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          validator: (val) => val!.isEmpty ? "Email wajib diisi" : null,
                        ),
                        const SizedBox(height: 12),
                        
                        // Input Kata Sandi
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscureText,
                          decoration: InputDecoration(
                            hintText: "Kata Sandi",
                            filled: true,
                            fillColor: const Color(0xFFE6E8E3).withValues(alpha: 0.5), 
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                              onPressed: () => setState(() => _obscureText = !_obscureText),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          validator: (val) => val!.isEmpty ? "Kata sandi wajib diisi" : null,
                        ),
                        
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text("Lupa Kata Sandi?", style: TextStyle(color: Color(0xFF9E5738), fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        
                        // Tombol Masuk Utama
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9E5738),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading 
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text("Masuk", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Panah Tautan Pendaftaran Akun Baru
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Belum punya akun? ", style: TextStyle(color: Color(0xFF3A4D3F), fontSize: 12)),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));
                        },
                        child: const Text("Daftar Sekarang", style: TextStyle(color: Color(0xFF9E5738), fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}