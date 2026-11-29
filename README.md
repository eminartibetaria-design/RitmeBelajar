# RITMEBELAJAR 📚⏰

**RITMEBELAJAR** adalah aplikasi perencana dan pengingat jadwal belajar mahasiswa berbasis Android yang dibangun menggunakan **Flutter** dan **Supabase**. Aplikasi ini mengintegrasikan manajemen mata kuliah, daftar tugas & deadline berprioritas, jadwal belajar mingguan, timer Pomodoro (25/5 menit), catatan materi kuliah, evaluasi grafik statistik, serta sistem rekomendasi prioritas belajar cerdas.

---

## 🎨 Tampilan & Palet Warna
- **Warna Utama:** Ungu Pastel (`#8E7AB5`)
- **Aksen:** Biru Lembut (`#7AA2E3`)
- **Surface & Background:** Putih Bersih & Off-White (`#F9F9FB`)
- **Desain:** Material 3, Clean Card Layout, Berbahasa Indonesia

---

## 🚀 Panduan Setup & Eksekusi

### 1. Eksekusi Skema Database di Supabase
1. Buka dashboard proyek Supabase Anda di [supabase.com](https://supabase.com).
2. Masuk ke menu **SQL Editor**.
3. Buka file [`database_schema.sql`](file:///c:/Users/ASUS/Downloads/ritme%20belajar/database_schema.sql) pada proyek ini, salin seluruh kodenya, lalu tempel dan klik **Run**.
4. Skrip tersebut akan otomatis membuat:
   - 6 Tabel (`profiles`, `courses`, `tasks`, `study_schedules`, `study_sessions`, `study_notes`).
   - Trigger registrasi otomatis `handle_new_user()`.
   - Kebijakan keamanan **Row Level Security (RLS)** pada setiap tabel.

---

### 2. Konfigurasi GitHub Repository Secrets (Untuk CI/CD Build APK)
Agar aplikasi dapat di-build menjadi file `.apk` secara otomatis di GitHub Actions:
1. Buat repository baru di GitHub dan lakukan *push* kode proyek ini:
   ```bash
   git init
   git add .
   git commit -m "feat: inisialisasi ritmebelajar flutter supabase"
   git branch -M main
   git remote add origin https://github.com/USERNAME/ritmebelajar.git
   git push -u origin main
   ```
2. Di repository GitHub Anda, buka menu **Settings** > **Secrets and variables** > **Actions**.
3. Tambahkan 2 **Repository Secrets**:
   - `SUPABASE_URL`: URL Project Supabase Anda (contoh: `https://xxxx.supabase.co`)
   - `SUPABASE_ANON_KEY`: Anon Public Key Supabase Anda
4. Begitu Anda melakukan push atau menjalankan workflow melalui tab **Actions** > **Build APK Android** > **Run workflow**, GitHub Actions akan meng-compile aplikasi dan menghasilkan artifact **`ritmebelajar-release-apk`** yang dapat langsung Anda unduh dan pasang di smartphone Android.

---

### 3. Menjalankan Aplikasi Secara Lokal (Development)
Jika Anda memiliki SDK Flutter terpasang di komputer:
```bash
# 1. Unduh dependensi
flutter pub get

# 2. Jalankan aplikasi dengan menyertakan kredensial Supabase
flutter run --dart-define=SUPABASE_URL="https://YOUR_PROJECT.supabase.co" --dart-define=SUPABASE_ANON_KEY="YOUR_ANON_KEY"
```

---

## 📦 Struktur Direktori Proyek

```
ritme_belajar/
├── .github/workflows/build_apk.yml  # Pipeline CI/CD GitHub Actions
├── android/                         # Konfigurasi Gradle Android (SDK 34)
├── database_schema.sql              # Skrip SQL Supabase + RLS
├── pubspec.yaml                     # Dependensi Flutter
├── lib/
│   ├── app.dart                     # Konfigurasi MaterialApp
│   ├── main.dart                    # Entry point & inisialisasi provider
│   ├── core/                        # Config, tema, warna, notifikasi
│   ├── features/                    # Modul fitur (Auth, Dashboard, Courses, dll.)
│   └── shared_widgets/              # Komponen widget kustom
└── README.md
```
