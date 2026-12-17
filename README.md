# Mutabaah Harian (iOS / iPhone)

Aplikasi **Mutabaah Ibadah Harian** native untuk iPhone (SwiftUI + iOS 17+ WidgetKit Interaktif), 100% offline, lengkap dengan **Widget Layar Depan Interaktif** serta **Rekap Mingguan & Bulanan**.

## Fitur Utama

1. **6 Amalan Harian Tetap**:
   - Tahajud
   - Matsurot Pagi
   - Sedekah Subuh
   - Dhuha
   - Matsurot Petang
   - Ngaji Al-Qur'an (target **20 halaman/hari**, tombol cepat `-1`, `+1`, `+2`, `+5`, dan input angka langsung)
2. **Widget Layar Depan iPhone Interaktif (iOS 17+)** — ukuran **Medium (4×2)** & **Large (4×4)**:
   - Ketuk langsung amalan di layar depan iPhone untuk mencentang (pakai `AppIntents`)
   - Tombol `-1`, `+1`, dan `+2` untuk mencatat halaman ngaji langsung dari widget
   - Otomatis sinkron ke aplikasi lewat App Group (`group.com.mutabaah.harian`)
3. **Rekap Mingguan & Bulanan**:
   - Grafik progress harian (bisa diketuk untuk membuka tanggal tersebut)
   - Matriks centang mingguan per amalan (`S S R K J S M`)
   - Kalender heatmap bulanan, detail amalan per tanggal, dan konsistensi per amalan

---

## Cara Build File `.ipa` Otomatis via GitHub (Tanpa Punya Mac)

Karena Apple mewajibkan macOS/Xcode untuk meng-compile aplikasi iPhone, project ini sudah dilengkapi workflow **GitHub Actions (macOS)** di `.github/workflows/build-ios-ipa.yml`.

1. Buat repository baru di GitHub (Public maupun Private).
2. Push seluruh isi folder `mutabaah-harian-ios` ke branch `main` (atau `master`):
   ```bash
   git init
   git add .
   git commit -m "Initial commit Mutabaah Harian iOS"
   git branch -M main
   git remote add origin https://github.com/<USERNAME>/<NAMA-REPO-IOS>.git
   git push -u origin main
   ```
3. Buka tab **Actions** di GitHub → pilih workflow **Build Mutabaah Harian iOS IPA**.
4. Tunggu beberapa menit hingga selesai (`Success`).
5. Download artifact **`MutabaahHarian-iOS-IPA`**, lalu ekstrak untuk mendapatkan file **`MutabaahHarian-iOS.ipa`**.

---

## Cara Pasang ke iPhone dari Windows (Gratis pakai Sideloadly / AltStore)

1. Install **Sideloadly** (https://sideloadly.io) dan **iTunes** (versi non-Microsoft Store) di Windows.
2. Sambungkan iPhone ke laptop dengan kabel USB, lalu pilih **Trust** di layar iPhone.
3. Buka **Sideloadly**, tarik file **`MutabaahHarian-iOS.ipa`** ke dalamnya, masukkan **Apple ID** Anda, lalu klik **Start**.
4. Setelah terpasang di iPhone, buka **Pengaturan → Umum → Manajemen VPN & Perangkat (Device Management)** → ketuk Apple ID Anda → pilih **Percayai (Trust)**.
   *(Catatan: Untuk akun Apple ID gratis, aplikasi perlu di-refresh setiap 7 hari lewat Sideloadly/SideStore. Jika memakai akun Apple Developer berbayar \$99/tahun, bisa langsung di-build/sign lewat Xcode atau TestFlight tanpa batas 7 hari.)*

---

## Cara Pasang Widget di Layar Depan iPhone

1. Tekan dan tahan area kosong di **Home Screen** iPhone hingga ikon bergoyang.
2. Ketuk tombol **`+`** (atau **Edit → Tambah Widget**) di pojok kiri atas.
3. Cari **Mutabaah Harian**, pilih ukuran **Sedang (Medium)** atau **Besar (Large)**, lalu ketuk **Tambah Widget**.
