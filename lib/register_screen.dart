import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Controller yang dipertahankan untuk kebutuhan identitas utama pembeli
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  // 3 Pilihan Jabatan Kampus sesuai kesepakatan blueprint tetap dipertahankan
  String _selectedJabatan = 'Mahasiswa';
  final List<String> _listJabatan = ['Mahasiswa', 'Dosen', 'Staff'];

  bool _isLoading = false;
  bool _obscureText = true;

  /// 🔥 FUNGSI REGISTRASI (BYPASS FIRESTORE): Menyimpan data akun langsung ke database
  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Validasi manual untuk memastikan email belum pernah dipakai pembeli lain
      QuerySnapshot emailCheck = await _firestore
          .collection('users')
          .where('email', isEqualTo: _emailController.text.trim())
          .get();

      if (emailCheck.docs.isNotEmpty) {
        throw Exception("Email kampus ini sudah terdaftar!");
      }

      // 2. Generate ID acak baru dari Firestore untuk dijadikan UID pembeli
      String generatedUid = _firestore.collection('users').doc().id;

      // 3. Simpan informasi data profil langsung ke Cloud Firestore koleksi 'users'
      await _firestore.collection('users').doc(generatedUid).set({
        'uid': generatedUid,
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'mahasiswa', // Dikunci sebagai pembeli (mahasiswa)
        'phone_wa': _phoneController.text.trim(),
        'jabatan': _selectedJabatan,
        'password': _passwordController.text.trim(), // Menyimpan string password untuk dicocokkan saat login bypass
        'created_at': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("🎉 Pendaftaran berhasil! Silakan masuk menggunakan akun baru."),
          backgroundColor: Color(0xFF4A5D4E),
        ),
      );

      // Balikkan pengguna ke halaman Login setelah berhasil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6E8E3), // Latar Sage Green soft
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Header Atas
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: Color(0xFFF4F3EE), shape: BoxShape.circle),
                    child: const Text("🧑‍🎓", style: TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Daftar Akun Pembeli",
                    style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w900, color: const Color(0xFF3A4D3F)),
                  ),
                  const SizedBox(height: 16),

                  // Card Utama Form
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F3EE), // Putih tulang
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Informasi Identitas",
                          style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF3A4D3F)),
                        ),
                        const SizedBox(height: 12),

                        // Input Nama Lengkap
                        _buildTextField(controller: _nameController, hint: "Nama Lengkap", icon: Icons.person_outline),
                        const SizedBox(height: 12),

                        // Input Email Kampus
                        _buildTextField(controller: _emailController, hint: "Email Kampus (@student.utb.ac.id)", icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 12),

                        // Input Kata Sandi
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscureText,
                          decoration: InputDecoration(
                            hintText: "Kata Sandi (Minimal 6 Karakter)",
                            filled: true,
                            fillColor: const Color(0xFFE6E8E3).withValues(alpha: 0.5),
                            prefixIcon: const Icon(Icons.lock_outline, size: 20, color: Color(0xFF3A4D3F)),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20),
                              onPressed: () => setState(() => _obscureText = !_obscureText),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          validator: (val) => val!.length < 6 ? "Kata sandi minimal 6 karakter" : null,
                        ),
                        const SizedBox(height: 12),

                        // Input Nomor WhatsApp Aktif
                        _buildTextField(controller: _phoneController, hint: "Nomor WhatsApp Aktif", icon: Icons.phone_android_outlined, keyboardType: TextInputType.phone),
                        const SizedBox(height: 12),

                        // Dropdown Pilihan Jabatan Kampus (3 Opsi Sesuai Aturan)
                        DropdownButtonFormField<String>(
                          initialValue: _selectedJabatan,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFE6E8E3).withValues(alpha: 0.5),
                            prefixIcon: const Icon(Icons.badge_outlined, size: 20, color: Color(0xFF3A4D3F)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          ),
                          items: _listJabatan.map((j) => DropdownMenuItem(value: j, child: Text(j, style: const TextStyle(fontSize: 14)))).toList(),
                          onChanged: (val) => setState(() => _selectedJabatan = val!),
                        ),
                        const SizedBox(height: 20),

                        // Tombol Registrasi (Terracotta Color)
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF9E5738),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _isLoading ? null : _handleRegister,
                            child: _isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : Text("Daftar Sekarang", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Link Kembali ke Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Sudah memiliki akun? ", style: TextStyle(color: Color(0xFF3A4D3F), fontSize: 12)),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                        },
                        child: const Text("Masuk di sini", style: TextStyle(color: Color(0xFF9E5738), fontWeight: FontWeight.bold, fontSize: 12)),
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

  /// 🛠️ REUSABLE COMPONENT: Mempercepat pembuatan Form Input Text
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFE6E8E3).withValues(alpha: 0.5),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF3A4D3F)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
      validator: (val) => val!.isEmpty ? "$hint wajib diisi" : null,
    );
  }
}