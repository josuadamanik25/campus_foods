const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const serviceAccount = require('./serviceAccountKey.json');

// 1. Inisialisasi Firebase Admin SDK menggunakan modular syntax
initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();

async function jalankanSeeding() {
  try {
    console.log('⏳ Memulai proses injeksi mockup data ke Cloud Firestore...');

    // ==========================================
    // SEEDING DATA KATALOG MAKANAN (foods)
    // ==========================================
    const dataMakanan = [
      {
        name: 'Nasi Goreng Gila',
        price: 20000,
        stock: 15,
        category: 'makanan',
        status: 'tersedia',
        created_at: FieldValue.serverTimestamp()
      },
      {
        name: 'Es Teh Manis',
        price: 5000,
        stock: 30,
        category: 'minuman',
        status: 'tersedia',
        created_at: FieldValue.serverTimestamp()
      },
      {
        name: 'Kentang Goreng',
        price: 12000,
        stock: 10,
        category: 'snack',
        status: 'tersedia',
        created_at: FieldValue.serverTimestamp()
      }
    ];

    console.log('📦 Mengunggah daftar katalog menu kustom...');
    for (const makanan of dataMakanan) {
      await db.collection('foods').add(makanan);
    }

    // ==========================================
    // SEEDING PROFILE DATA ADMIN KANTIN (users)
    // ==========================================
    // Menggunakan UID asli hasil registrasi akun admin@gmail.com
    const adminUid = 'WU2RRGXsIIUw1Xz99XHk2sH5uRl2'; 

    console.log('👤 Mengunggah data profil Admin Kantin ke koleksi users...');
    await db.collection('users').doc(adminUid).set({
      uid: adminUid,
      name: 'Kantin Ibu Ani',
      email: 'admin@gmail.com', // Sinkron dengan Firebase Auth
      password: 'admin123',     // 🔥 SEKARANG FIELD PASSWORD SUDAH DIINJEKSI OTOMATIS DI SINI!
      role: 'kantin', 
      jabatan: 'Staff',
      created_at: FieldValue.serverTimestamp()
    });

    console.log('🎉 [SUKSES TOTAL] Semua mockup data berhasil diunggah ke Firebase Firestore!');
  } catch (error) {
    console.error('❌ [ERROR] Terjadi kegagalan saat proses seeding data:', error);
  } finally {
    process.exit();
  }
}

// Jalankan fungsi utama
jalankanSeeding();