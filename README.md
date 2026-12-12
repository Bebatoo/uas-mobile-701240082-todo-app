# Aplikasi Todo List (UAS Mobile)

Aplikasi daftar tugas harian untuk Android yang dibangun dengan Flutter.
Data disimpan di SQLite lewat `sqflite`, state dikelola dengan Riverpod, dan
navigasi memakai `go_router`.

| | |
|---|---|
| Nama | Albatin Novriyadi |
| NIM | 701240082 |
| Program studi | Sistem Informasi |
| Mata kuliah | UAS Pemograman Mobile |
| Framework | Flutter 3.47 (Dart 3.13) |

## Unduh

APK rilis: **todo v1.0.0** — 53,5 MB (Android, semua arsitektur)

<https://github.com/Bebatoo/uas-mobile-701240082-todo-app/releases/latest>

Pasang lewat pengelola berkas di HP, atau dari komputer:

```bash
adb install -r todo-v1.0.0.apk
```

SHA-256 `b718440507f3b25c8c4cf7be342e36d5e2f6cde64148f9e828a4fda89243f5c8`.
APK ditandatangani dengan kunci debug: cukup untuk dipasang langsung, bukan
untuk diunggah ke Play Store.

## Fitur

- **CRUD penuh**: tambah tugas, ubah, hapus, dan tandai selesai/belum selesai.
- **Filter per tanggal**: kepala halaman menampilkan tanggal yang dipilih,
  daftar hanya berisi tugas pada tanggal itu, dan tombol "Hari ini" untuk
  kembali ke hari berjalan.
- **Sembilan kategori** (pekerjaan, pribadi, pendidikan, kesehatan, rumah,
  belanja, sosial, perjalanan, lainnya) dengan ikon dan warna pembeda.
- **Progres harian**: "2 dari 5 tugas selesai" beserta bilah kemajuan.
- **Penyimpanan lokal**: data tetap ada setelah aplikasi ditutup, tanpa
  koneksi internet.
- **Antarmuka bahasa Indonesia**, termasuk nama hari dan bulan pada pemilih
  tanggal.
- **Keadaan kosong dan gagal** selalu menyebut sebab dan langkah berikutnya.
- **Pengingat terjadwal**: dari rincian tugas, pengguna memilih jeda 5 menit
  sampai 1 hari; notifikasi muncul walau aplikasi sudah ditutup.

## Struktur proyek

```
lib/
├── main.dart                     Titik masuk, inisialisasi locale id_ID
├── app/app.dart                  MaterialApp.router + tema + locale
├── config/
│   ├── routes/                   Daftar rute dan GoRouter
│   └── theme/                    Skema warna Material 3
├── data/
│   ├── models/task.dart          Model Task + serialisasi ke Map
│   ├── datasource/               Query SQLite (tabel tasks)
│   └── repositories/             Perantara datasource untuk lapisan state
├── providers/
│   ├── date_provider.dart        Tanggal yang sedang dilihat
│   └── task/                     TaskState, TaskNotifier, tasksProvider
├── screens/                      HomeScreen, TaskFormScreen
├── services/                     NotificationService untuk pengingat lokal
├── utils/                        Helper tanggal, kategori, snackbar, kunci DB
└── widgets/                      TaskTile, TaskDetailsSheet, EmptyState, dll.
```

Alur data satu arah: `TaskFormScreen` → `TaskNotifier` → `TaskRepository` →
`TaskDatasource` → SQLite, lalu `TaskNotifier` memuat ulang daftar dan UI
membangun ulang dari `tasksProvider`.

## Skema database

```sql
CREATE TABLE tasks (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  title       TEXT    NOT NULL,
  note        TEXT    NOT NULL DEFAULT '',
  category    TEXT    NOT NULL,
  date        TEXT    NOT NULL,   -- yyyy-MM-dd
  time        TEXT    NOT NULL,   -- HH:mm
  isCompleted INTEGER NOT NULL DEFAULT 0
);
```



## Pengingat

Di rincian tugas ada tombol **Ingatkan saya** dengan pilihan jeda 5, 15, 30
menit, 1 jam, 3 jam, atau 1 hari. Notifikasi dijadwalkan oleh sistem Android
(`flutter_local_notifications` + `timezone`), jadi tetap muncul saat aplikasi
ditutup dan tanpa internet. Ini notifikasi lokal, bukan pesan dari server.

- Izin `POST_NOTIFICATIONS` diminta saat pengingat pertama dipasang.
- Kalau izin alarm presisi (`SCHEDULE_EXACT_ALARM`) belum diberikan, pengingat
  tetap dipasang memakai mode tidak presisi, sehingga bisa bergeser beberapa
  menit ketika perangkat dalam mode hemat daya.
- Satu tugas punya satu pengingat: memasang jeda baru menggantikan yang lama.
- Pengingat dibatalkan otomatis saat tugas ditandai selesai atau dihapus.
- Jadwal dipulihkan setelah perangkat menyala ulang lewat
  `ScheduledNotificationBootReceiver`.

## Menjalankan

```bash
flutter pub get
flutter run          # butuh perangkat atau emulator Android
flutter build apk --debug
```

`sqflite` memakai SQLite bawaan Android, jadi aplikasi ini tidak berjalan di
Windows desktop maupun web.

## Pemeriksaan mutu

```bash
flutter analyze      # tidak ada temuan
flutter test         # 33 test lulus
```

Cakupan test:

- `test/models/task_test.dart` — serialisasi, nilai aman untuk data rusak,
  filter tanggal, `copyWith`.
- `test/utils/helpers_test.dart` — konversi tanggal/waktu ISO, format
  Indonesia, label progres.
- `test/providers/task_notifier_test.dart` — pemuatan, tambah, ubah status,
  hapus, dan jalur kegagalan penyimpanan memakai repository tiruan.
- `test/widgets/widgets_test.dart` — `EmptyState` dan `TaskTile` beserta
  aksinya.
- `test/utils/reminder_option_test.dart` — pilihan jeda pengingat dan id
  notifikasi per tugas.
- `test/widgets/reminder_sheet_test.dart` — memilih jeda menutup sheet dengan
  pilihan yang benar.

## Catatan rancangan

Beberapa hal sengaja dibuat berbeda dari contoh aplikasi todo Riverpod yang
menjadi acuan, karena contoh itu membawa masalah yang muncul saat dipakai:

1. **Tanggal disimpan ISO, bukan hasil `DateFormat`.** Contoh menyimpan
   `Dec 10, 2026` lalu mem-parse ulang dengan pola yang sama; hasilnya rusak
   begitu bahasa perangkat berubah. Di sini database menyimpan `2026-12-10`
   dan format tampilan dibuat saat render.
2. **Tanggal filter dan tanggal form dipisah.** Pada contoh keduanya memakai
   satu provider, sehingga memilih tanggal saat menambah tugas ikut mengubah
   daftar yang sedang dilihat. Sekarang `selectedDateProvider` hanya untuk
   halaman utama, sedangkan form menyimpan tanggalnya sendiri.
3. **`insert` tidak menyertakan `id`.** Menyertakan `id` bernilai `null`
   membuat SQLite tidak memberi nomor baru pada sebagian versi, sehingga
   tugas baru bisa saling menimpa.
4. **Ada layar ubah**, sehingga CRUD lengkap dan tidak perlu hapus lalu
   tambah ulang hanya untuk membetulkan judul.
5. **`isLoading` dan `errorMessage` ada di state**, jadi layar bisa
   membedakan "sedang memuat", "gagal dimuat", dan "memang kosong".
