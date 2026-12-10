# Nadyahsa
<img width="2048" height="2048" alt="App_Logo" src="https://github.com/user-attachments/assets/2847a52d-e371-4e17-a659-a34a2dbbe64e" />

Aplikasi pendamping ibadah harian berbasis **Flutter** yang dirancang *offline-first* dengan antarmuka lembut bertema *pastel oil painting* (impasto). Membantu mencatat target ibadah harian, membaca kumpulan doa dan dzikir lengkap dengan tasbih digital, serta mengatur pengingat waktu sholat wajib maupun ibadah sunnah langsung di perangkat.

## Fitur Utama

* **Beranda & Catatan Ibadah Harian (`HomeScreen`)**
  * Pelacakan target ibadah harian dan penyimpanan catatan refleksi ibadah secara lokal.
  * Tampilan kartu bernuansa tekstur lukisan cat minyak (*impasto*).
* **Kumpulan Doa (`DoaFoldersScreen`, `DoaGridScreen`, `DoaSlideScreen`)**
  * Pengelompokan doa berdasarkan folder/kategori.
  * Tampilan kisi (*grid*) dan mode baca geser (*slide*) yang nyaman.
* **Dzikir & Tasbih Digital (`DzikirFoldersScreen`, `DzikirListScreen`, `DzikirTasbihScreen`)**
  * Daftar bacaan dzikir per kategori beserta penghitung tasbih digital interaktif.
* **Pengingat Sholat & Ibadah (`PengingatScreen`)**
  * Jadwal pengingat otomatis untuk sholat 5 waktu serta pengingat ibadah sunnah/custom.
  * Fitur **Snooze** (5, 10, atau 15 menit), pengaturan getar, dan notifikasi terjadwal di latar belakang menggunakan nada notifikasi default perangkat.
* **100% Offline-First (`HiveService`)**
  * Seluruh data doa, dzikir, target harian, dan pengaturan alarm tersimpan secara lokal di perangkat tanpa memerlukan koneksi internet.

## Struktur Proyek

```text
nadyahsa/
├── android/                  # Konfigurasi native Android (Manifest, Gradle, Launcher Icons)
├── assets/
│   ├── icons/                # Ikon aplikasi & tombol tasbih impasto
│   ├── images/               # Ilustrasi hero (hero_oil_sky.png)
│   └── textures/             # Tekstur kartu pastel impasto (blue, lavender, pink, sage, yellow)
├── ios/                      # Konfigurasi native iOS
├── lib/
│   ├── core/
│   │   ├── constants/        # Palet warna aplikasi (app_colors.dart)
│   │   └── theme/            # Konfigurasi tema & tipografi (app_theme.dart)
│   ├── models/               # Model data Hive (doa, dzikir, ibadah_note, daily_target, reminder)
│   ├── screens/
│   │   ├── doa/              # Layar folder, grid, dan slide bacaan doa
│   │   ├── dzikir/           # Layar folder, daftar, dan tasbih digital dzikir
│   │   ├── home/             # Layar beranda & detail catatan ibadah
│   │   ├── main_nav/         # Navigasi utama bottom bar
│   │   └── pengingat/        # Layar pengaturan jadwal pengingat & alarm
│   ├── services/
│   │   ├── hive_service.dart         # Inisialisasi & manajemen database lokal Hive
│   │   └── notification_service.dart # Penjadwalan notifikasi latar belakang & snooze
│   ├── widgets/
│   │   └── impasto_card.dart # Komponen kartu kustom bertekstur impasto
│   └── main.dart             # Entry point aplikasi
└── pubspec.yaml              # Daftar dependensi & registrasi aset
```
## Teknologi & Dependensi Utama

* **Framework:** Flutter (Dart SDK)
* **Local Storage:** `hive` & `hive_flutter`
* **Local Notifications & Timezone:** `flutter_local_notifications`, `timezone`, `flutter_timezone`
* **Utilities:** `uuid`, `intl`

## Cara Menjalankan Proyek

1. **Clone repositori ini**
   ```bash
   git clone [https://github.com/username-kamu/nadyahsa.git](https://github.com/username-kamu/nadyahsa.git)
   cd nadyahsa
   ```
2. **Unduh semua dependensi**
   ```bash
   flutter pub get
   ```
3. **Jalankan di emulator atau perangkat fisik**
   ```bash
   flutter run
   ```
