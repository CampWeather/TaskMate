# TaskMate PM — Tools Project Manager untuk Memantau Tim

Aplikasi Android berbasis **Flutter** bagi Project Manager untuk membagi tugas ke tim, mengelompokkan tugas per **divisi** dan **prioritas**, mengatur **jadwal dan deadline**, serta memantau **progres proyek**.
Semua data disimpan secara lokal dengan **SQLite (sqflite)**. State dikelola dengan **Provider (pola MVVM)**, dan UI memakai **Material Design 3**.

Tim: **Gold Glory Gospel**
Pengembang:
- Yuwand Arteta Hydri Wahyu Putra — NRP 5053251020
- Rilo Zidane Afrianta Tambunan — NRP 5053251048

---

## 1. Cara menjalankan

```bash
cd taskmate

# Buat folder platform Android (file lib/ yang sudah ada TIDAK ditimpa)
flutter create --org com.rilo --project-name taskmate --platforms android .

flutter pub get
flutter analyze          # cek error/peringatan
flutter test             # unit test
flutter run              # jalankan di emulator / HP

flutter build apk --release
#   -> build/app/outputs/flutter-apk/app-release.apk
```

Opsional: ubah nama aplikasi di launcher HP pada `android/app/src/main/AndroidManifest.xml` menjadi `android:label="TaskMate PM"`.

> Jika sebelumnya versi lama TaskMate sudah terpasang, database versi baru (`taskmate_pm.db`) dibuat terpisah, jadi tidak ada konflik.

---

## 2. Fitur

| Halaman | Isi |
|---|---|
| **Dashboard** | Progres keseluruhan, kartu tiap proyek (progres tugas dibanding waktu berjalan, status kesehatan), progres per divisi, grafik status, prioritas, dan beban kerja anggota |
| **Tugas** | Daftar tugas tim, pencarian real-time, filter status/proyek/divisi/prioritas, **kelompokkan** per Divisi, Prioritas, Proyek, atau PIC, swipe untuk hapus |
| **Jadwal** | Tugas dikelompokkan menjadi Terlambat, Hari Ini, Besok, 7 Hari ke Depan, dan Mendatang |
| **Proyek** | CRUD proyek (nama, deskripsi, tanggal mulai, deadline, warna) |
| **Detail Proyek** | Status kesehatan, progres dibanding waktu, metrik, progres per divisi, dan daftar tugas proyek |
| **Tim** | Tab Anggota (CRUD, beban kerja) dan tab Divisi (CRUD) |
| **Tugas per Anggota** | Ringkasan aktif/selesai/terlambat dan daftar tugas seorang anggota |
| **Form Tugas** | Proyek, divisi, PIC (otomatis disaring per divisi), tanggal mulai, deadline, prioritas, dan status |
| **Detail Tugas** | Info lengkap, jadwal dan durasi, ubah status, edit, hapus |
| **Pengaturan** | Dark mode, hapus tugas selesai, tentang aplikasi |

### Status kesehatan proyek (`ProjectProgress.compute`)

| Status | Aturan |
|---|---|
| Selesai | Semua tugas selesai |
| Lewat Deadline | Tanggal akhir proyek sudah lewat dan tugas belum selesai semua |
| Belum Mulai | Belum masuk tanggal mulai proyek |
| Berisiko | Ada tugas terlambat **atau** progres tugas tertinggal lebih dari 15% dari waktu yang sudah berjalan |
| On Track | Selain kondisi di atas |

---

## 3. Struktur folder (MVVM)

```
lib/
├── main.dart                         # Entry point, MultiProvider, tema
├── models/
│   ├── task.dart                     # Task + enum TaskPriority, TaskStatus
│   ├── project.dart                  # Project
│   ├── division.dart                 # Division
│   ├── member.dart                   # Member (anggota)
│   └── project_progress.dart         # Logika progres & kesehatan proyek
├── data/                             # Lapisan data SQLite
│   ├── database_helper.dart          #   Membuat DB, 4 tabel, data awal divisi
│   ├── task_repository.dart
│   ├── project_repository.dart
│   └── team_repository.dart          #   Divisi + anggota
├── viewmodels/                       # ChangeNotifier + Provider
│   ├── task_viewmodel.dart           #   Filter, grup, jadwal, statistik, CRUD
│   ├── project_viewmodel.dart
│   ├── team_viewmodel.dart
│   └── theme_viewmodel.dart          #   Dark mode (SharedPreferences)
├── screens/                          # 12 halaman
│   ├── main_shell.dart               #   NavigationBar 5 tab
│   ├── dashboard_screen.dart
│   ├── task_list_screen.dart
│   ├── schedule_screen.dart
│   ├── project_list_screen.dart
│   ├── project_form_screen.dart
│   ├── project_detail_screen.dart
│   ├── team_screen.dart
│   ├── member_tasks_screen.dart
│   ├── task_form_screen.dart
│   ├── task_detail_screen.dart
│   └── settings_screen.dart
├── widgets/                          # Komponen UI reusable
└── utils/                            # Tema, warna, format tanggal, info aplikasi
test/widget_test.dart                 # Unit test model, progres proyek, ViewModel
```

---

## 4. ERD

```
projects                  divisions                members
---------------           ---------------          ----------------------
id PK                     id PK                    id PK
name                      name                     name
description               color_index              role
start_date                     │ 1                 division_id FK → divisions (SET NULL)
end_date                       │                         │ 1
color_index                    │                         │
created_at                     │                         │
   │ 1                         │                         │
   │                           │                         │
   │ N                         │ N                       │ N
   └──────────────────────── tasks ──────────────────────┘
                         id PK
                         title, description
                         project_id  FK → projects  (CASCADE)
                         division_id FK → divisions (SET NULL)
                         member_id   FK → members   (SET NULL)   ← PIC
                         start_date, deadline
                         priority (0 Rendah, 1 Sedang, 2 Tinggi)
                         status   (0 Belum, 1 Proses, 2 Selesai)
                         created_at
```

* Menghapus **proyek** ikut menghapus semua tugasnya (ada konfirmasi).
* Menghapus **divisi** atau **anggota** tidak menghapus tugas. Kolom divisi/PIC pada tugas hanya dikosongkan.

---

## 5. Pemetaan ke rubrik

| Aspek (bobot) | Implementasi |
|---|---|
| UI/UX & desain (15) | Material 3, NavigationBar, kartu berwarna per divisi/proyek, badge status, empty state, dark mode |
| Navigasi & struktur halaman (10) | 12 halaman, `Navigator.push`/`pop`, TabBar di halaman Tim |
| Fungsionalitas (20) | Pengelompokan, filter, jadwal, progres proyek, beban kerja anggota |
| CRUD (15) | CRUD penuh untuk Proyek, Divisi, Anggota, dan Tugas |
| Database & persistensi (15) | SQLite 4 tabel berelasi (FK, CASCADE/SET NULL, transaksi) |
| State management & struktur kode (10) | MVVM: Model, Repository, ViewModel (Provider), View |
| Validasi & pengujian (5) | Validasi form + unit test (`flutter test`) |

| Bonus | Status |
|---|---|
| Dark Mode (+2) | ✅ |
| MVVM dengan Provider (+3) | ✅ |
| Grafik statistik (+2) | ✅ Dashboard & Detail Proyek |
| Pencarian real-time (+2) | ✅ Halaman Tugas |
| Notifikasi lokal (+2) | ✅ Pengingat deadline otomatis (`flutter_local_notifications`) |

---

## 6. Daftar uji (dokumentasi dan video)

| No | Skenario | Hasil yang diharapkan |
|---|---|---|
| 1 | Simpan proyek dengan nama kosong | "Nama proyek wajib diisi" |
| 2 | Deadline proyek sebelum tanggal mulai | "Deadline tidak boleh sebelum tanggal mulai" |
| 3 | Nama proyek, divisi, atau anggota yang sudah ada | Pesan "sudah dipakai/ada/terdaftar" |
| 4 | Tambah tugas tanpa proyek atau divisi | Muncul pesan error di kolom tersebut |
| 5 | Deadline tugas melewati deadline proyek | "Melewati deadline proyek (tanggal)" |
| 6 | Pilih divisi Backend | Pilihan PIC hanya berisi anggota Backend |
| 7 | Tambah, edit, dan hapus tugas | Data berubah di Tugas, Jadwal, Dashboard, dan Detail Proyek |
| 8 | Centang tugas selesai | Progres proyek dan divisi naik |
| 9 | Kelompokkan per Divisi atau Prioritas | Daftar tugas terbagi per kelompok |
| 10 | Ketik nama anggota di kolom cari | Tugas milik anggota itu langsung tersaring |
| 11 | Tugas dengan deadline yang sudah lewat | Label "Terlambat", proyek menjadi "Berisiko" |
| 12 | Hapus divisi atau anggota | Tugas tetap ada, divisi/PIC dikosongkan |
| 13 | Hapus proyek | Muncul konfirmasi, proyek dan tugasnya terhapus |
| 14 | Tutup aplikasi sepenuhnya, lalu buka lagi | Semua data dan tema tetap tersimpan |
