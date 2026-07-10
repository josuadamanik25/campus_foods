import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import 'kantin_screen.dart';
import 'courier_screen.dart';

void main() async {
  // 1. Wajib pastikan seluruh widget Flutter terinisialisasi sebelum Firebase berjalan
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Inisialisasi Koneksi ke Layanan Cloud Firebase
  await Firebase.initializeApp();
  
  runApp(const CampusFoodsApp());
}

class CampusFoodsApp extends StatelessWidget {
  const CampusFoodsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFoods UTB',
      debugShowCheckedModeBanner: false,
      
      // 🎨 KONFIGURASI TEMA WARNA UTAMA (Persis Kombinasi Sage Green & Terracotta di Gambar)
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFE6E8E3), // Latar sage green super soft
        primaryColor: const Color(0xFF4A5D4E), // Sage green tua untuk AppBar
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A5D4E),
          primary: const Color(0xFF4A5D4E),
          secondary: const Color(0xFF9E5738), // Terracotta kustom untuk tombol utama aksi
          surface: const Color(0xFFF4F3EE), // Putih tulang untuk background card/box input
        ),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF4A5D4E),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w900,
            fontSize: 16,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // 🚪 HALAMAN UTAMA SAAT APLIKASI PERTAMA KALI DIBUKA
      home: const LoginScreen(),

      // 🚦 REGISTER POINTER NAVIGASI GLOBAL
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        // 🔥 FIX: Menyuntikkan parameter customerUid default agar tidak memicu compile error
        '/dashboard': (context) => const DashboardScreen(customerUid: ''),
        '/kantin': (context) => const KantinScreen(),
        '/courier': (context) => const CourierScreen(),
      },
    );
  }
}