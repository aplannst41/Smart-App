# Smart App - Sistem Pendukung Keputusan

Aplikasi **Smart App** adalah aplikasi berbasis Flutter yang membantu pengguna dalam melakukan analisis keputusan menggunakan metode SMART (Simple Multi Attribute Rating Technique). Aplikasi ini menyediakan antarmuka yang user-friendly untuk melakukan analisis multi-kriteria dan mendukung pengambilan keputusan yang lebih baik.

## 🚀 Fitur Utama

### 📊 Analisis Keputusan
- **Input Data**: Masukkan data kriteria dan alternatif untuk dianalisis menggunakan metode SMART
- **Perhitungan Otomatis**: Sistem akan menghitung skor dan ranking alternatif secara otomatis
- **Visualisasi Hasil**: Tampilan hasil analisis yang mudah dipahami dengan grafik dan tabel

### 📚 Pembelajaran
- **Tutorial Interaktif**: Pelajari cara kerja metode SMART dan aplikasinya
- **Contoh Kasus**: Berbagai contoh kasus untuk memahami implementasi metode SMART
- **Penjelasan Detail**: Penjelasan lengkap tentang setiap langkah dalam proses analisis

### 📈 Pelacakan Progres
- **Riwayat Analisis**: Lihat riwayat analisis yang telah dilakukan sebelumnya
- **Statistik**: Pantau perkembangan dan pola analisis Anda
- **Export Data**: Simpan hasil analisis untuk referensi masa depan

### 👤 Manajemen Profil
- **Profil Pengguna**: Kelola informasi profil pengguna
- **Preferensi**: Atur preferensi aplikasi sesuai kebutuhan

## 🛠️ Teknologi yang Digunakan

- **Framework**: Flutter 3.6.0+
- **Database**: SQLite (sqflite) untuk penyimpanan lokal
- **Cloud Database**: Firebase Firestore untuk sinkronisasi data
- **State Management**: StatefulWidget dan Provider pattern
- **UI Components**: Material Design 3

## 📱 Platform yang Didukung

- ✅ Android
- ✅ iOS  
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🚀 Instalasi dan Menjalankan Aplikasi

### Prasyarat
- [Flutter SDK](https://flutter.dev/docs/get-started/install) versi 3.6.0 atau lebih baru
- [Dart SDK](https://dart.dev/get-dart) (sudah termasuk dengan Flutter)
- Android Studio / Xcode (untuk menjalankan di emulator atau perangkat fisik)
- Git (untuk clone repository)

### Langkah Instalasi

1. **Clone repository**
   ```bash
   git clone https://github.com/username/smart_app.git
   cd smart_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Firebase (Opsional)**
   - Buat project Firebase di [Firebase Console](https://console.firebase.google.com/)
   - Download `google-services.json` untuk Android dan `GoogleService-Info.plist` untuk iOS
   - Letakkan file-file tersebut di folder yang sesuai

4. **Jalankan aplikasi**
   
   **Untuk Android:**
   ```bash
   flutter run
   ```
   
   **Untuk iOS:**
   ```bash
   flutter run
   ```
   
   **Untuk Web:**
   ```bash
   flutter run -d chrome
   ```
   
   **Untuk Windows:**
   ```bash
   flutter run -d windows
   ```

## 📖 Cara Menggunakan Aplikasi

### 1. Memulai Analisis Baru
1. Buka aplikasi dan pilih menu **"Input Data"**
2. Masukkan nama proyek atau kasus yang akan dianalisis
3. Tambahkan kriteria-kriteria yang akan digunakan untuk evaluasi
4. Masukkan bobot untuk setiap kriteria (total bobot harus = 100%)
5. Tambahkan alternatif-alternatif yang akan dievaluasi
6. Berikan skor untuk setiap alternatif pada setiap kriteria

### 2. Melihat Hasil Analisis
1. Setelah semua data dimasukkan, sistem akan menghitung skor total
2. Hasil akan ditampilkan dalam bentuk ranking alternatif
3. Anda dapat melihat detail perhitungan untuk setiap alternatif
4. Simpan hasil analisis untuk referensi masa depan

### 3. Mengelola Riwayat
1. Akses menu **"Riwayat"** untuk melihat analisis sebelumnya
2. Pilih analisis yang ingin dilihat kembali
3. Bandingkan hasil dari berbagai analisis
4. Export data jika diperlukan

### 4. Belajar Metode SMART
1. Buka menu **"Pembelajaran"** untuk memahami metode SMART
2. Ikuti tutorial interaktif yang tersedia
3. Pelajari contoh-contoh kasus yang disediakan
4. Pahami cara interpretasi hasil analisis

## 📁 Struktur Project

```
smart_app/
├── lib/
│   ├── main.dart                 # Entry point aplikasi
│   ├── screens/                  # Halaman-halaman aplikasi
│   │   ├── home_screen.dart      # Halaman utama
│   │   ├── input_screen.dart     # Input data analisis
│   │   ├── history_screen.dart   # Riwayat analisis
│   │   ├── learning_screen.dart  # Tutorial pembelajaran
│   │   ├── progress_screen.dart  # Statistik progres
│   │   ├── profile_screen.dart   # Profil pengguna
│   │   └── loading_screen.dart   # Splash screen
│   ├── models/                   # Model data
│   │   ├── criteria.dart         # Model kriteria
│   │   └── alternative.dart      # Model alternatif
│   ├── data/                     # Pengelolaan data
│   │   ├── database_helper.dart  # SQLite helper
│   │   ├── firestore_service.dart # Firebase service
│   │   └── data.dart             # Data management
│   ├── utils/                    # Fungsi utilitas
│   │   └── smart_method.dart     # Implementasi metode SMART
│   └── widgets/                  # Widget custom
│       ├── background_effects.dart
│       ├── loading_effects.dart
│       ├── particle_system.dart
│       ├── splash_logo.dart
│       └── text_effects.dart
├── android/                      # Konfigurasi Android
├── ios/                         # Konfigurasi iOS
├── web/                         # Konfigurasi Web
├── windows/                     # Konfigurasi Windows
├── macos/                       # Konfigurasi macOS
├── linux/                       # Konfigurasi Linux
├── test/                        # Unit tests
├── pubspec.yaml                 # Dependencies
└── README.md                    # Dokumentasi
```

## 🔧 Konfigurasi

### Firebase Setup
1. Buat project baru di [Firebase Console](https://console.firebase.google.com/)
2. Enable Firestore Database
3. Download konfigurasi untuk platform yang Anda gunakan:
   - Android: `google-services.json`
   - iOS: `GoogleService-Info.plist`
4. Letakkan file konfigurasi di folder yang sesuai

### Environment Variables
Buat file `.env` di root project (opsional):
```
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
```

## 🧪 Testing

Jalankan test dengan perintah:
```bash
flutter test
```

## 📦 Build untuk Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🤝 Kontribusi

Kontribusi sangat diterima! Berikut cara berkontribusi:

1. Fork repository ini
2. Buat branch fitur baru (`git checkout -b feature/AmazingFeature`)
3. Commit perubahan Anda (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

### Guidelines untuk Kontribusi
- Ikuti style guide Dart/Flutter yang sudah ada
- Tambahkan test untuk fitur baru
- Update dokumentasi jika diperlukan
- Pastikan semua test pass sebelum submit PR

## 🐛 Melaporkan Bug

Jika Anda menemukan bug, silakan buat issue dengan informasi:
- Deskripsi bug yang jelas
- Langkah-langkah untuk reproduce bug
- Screenshot jika diperlukan
- Informasi device/platform

## 📄 Lisensi

Distributed under the MIT License. See `LICENSE` for more information.

## 👥 Tim Pengembang

- **Developer**: [aplannst41]
- **Email**: [aplannst41@gmail.com]
- **GitHub**: [@aplannst41](https://github.com/aplannst41)

## 🙏 Acknowledgments

- Flutter team untuk framework yang luar biasa
- Firebase team untuk layanan backend
- Komunitas Flutter Indonesia untuk dukungan dan inspirasi

---

**Smart App** - Membantu Anda membuat keputusan yang lebih baik dengan metode SMART! 🎯
