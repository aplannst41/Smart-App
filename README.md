# Smart App

Aplikasi **Smart App** adalah aplikasi berbasis Flutter yang membantu pengguna dalam melakukan analisis, pembelajaran, dan pelacakan progres menggunakan metode SMART (Simple Multi Attribute Rating Technique). Aplikasi ini menyediakan fitur input data, riwayat, pembelajaran, dan profil pengguna.

## Fitur Utama
- **Input Data**: Masukkan data kriteria dan alternatif untuk dianalisis menggunakan metode SMART.
- **Riwayat**: Lihat riwayat analisis yang telah dilakukan sebelumnya.
- **Pembelajaran**: Pelajari cara kerja metode SMART dan aplikasinya.
- **Progres**: Pantau perkembangan dan hasil analisis Anda.
- **Profil**: Kelola informasi profil pengguna.

## Instalasi dan Menjalankan Aplikasi

### Prasyarat
- [Flutter](https://flutter.dev/docs/get-started/install) sudah terpasang di komputer Anda.
- Android Studio/Xcode (untuk menjalankan di emulator atau perangkat fisik).

### Langkah Instalasi
1. **Clone repository ini**
   ```bash
   git clone <url-repo-anda>
   cd smart_app
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Jalankan aplikasi**
   - Untuk Android/iOS:
     ```bash
     flutter run
     ```
   - Untuk Web:
     ```bash
     flutter run -d chrome
     ```

## Cara Menggunakan Aplikasi
1. **Buka aplikasi** di perangkat Anda.
2. **Navigasi ke halaman Input** untuk memasukkan data kriteria dan alternatif.
3. **Lakukan analisis** menggunakan metode SMART.
4. **Lihat hasil dan riwayat** pada halaman Riwayat.
5. **Pelajari metode SMART** di halaman Pembelajaran.
6. **Pantau progres** Anda di halaman Progres.
7. **Kelola profil** di halaman Profil.

## Struktur Folder Penting
- `lib/` : Berisi kode utama aplikasi Flutter
  - `screens/` : Halaman-halaman utama aplikasi
  - `models/` : Model data aplikasi
  - `data/` : Pengelolaan data dan database
  - `utils/` : Fungsi utilitas/metode SMART
  - `widgets/` : Widget custom

## Kontribusi
Pull request sangat diterima! Untuk perubahan besar, silakan buka issue terlebih dahulu untuk mendiskusikan apa yang ingin Anda ubah.

## Lisensi
Aplikasi ini menggunakan lisensi [MIT](LICENSE) (atau sesuaikan dengan lisensi Anda).
