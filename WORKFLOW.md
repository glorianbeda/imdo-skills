# 📖 Panduan Lengkap Dual-Track Improvements Workflow

Dokumen ini menjelaskan cara kerja **Dual-Track Improvements Workflow** secara detail agar Anda dan tim dapat berkolaborasi dengan AI Agent secara terstruktur, aman dari konflik file, dan minim *rework*.

---

## 1. Filosofi Utama

1. **Capture First (`/notes`)**: Tampung ide, bug, dan catatan mentah di `.imdo/notes.json` tanpa mengganggu fokus pengerjaan saat ini.
2. **Option-Driven Discussion (`/discuss`)**: Jangan langsung menulis kode. Bedah masalah dan ubah menjadi pertanyaan **pilihan ganda (`A` / `B` / `C` + `Recommended`)** di `.imdo/discussions.json` agar user cukup memilih jawaban lewat CLI atau **Herdr Harness**.
3. **Decoupled Dual-Track (`/improvements`)**: Baca seluruh opsi terpilih, lalu pecah pekerjaan menjadi **Track A (Frontend)** dan **Track B (Backend)** dengan *Kontrak Antarmuka* jelas di Master Tracker.
4. **Named Workers & Parallel Execution (`/do`)**: Tugaskan task ke worker bernama (`Kael · Frontend`, `Nora · Backend`, `Raka · Verifier`) dengan file locking & sinkronisasi `.imdo/state.json` real-time ke grafik pipeline n8n.
5. **Dedicated Deployer (`/deployer` / `/release*`)**: Setelah topik selesai (`🟢 ALL TASKS COMPLETED`), agen **Deployer** (`Sora · Deployer`) melakukan pre-flight check, merangkum `CHANGELOG.md`, membersihkan `docs/improvements/` (tanpa menghapus catatan mentah aktif!), bump versi, tag, dan push.

Lihat [HARNESS_SCHEMA.md](./HARNESS_SCHEMA.md) untuk kontrak JSON lengkap antara CLI dan **IMDO Herdr Harness**.

---

## 2. Struktur Folder Output di Proyek Anda

Saat Anda menjalankan `/improvements <topik>`, skill akan membuat struktur berikut di dalam proyek Anda:

```text
docs/improvements/2026-12-08_improvements/
├── 01-export-laporan-prd.md
└── tasks/
    ├── .locks/                                  # Lockfile otomatis saat eksekusi
    ├── 00-master-tracker-export-laporan.md      # Kontrak API/UI & checklist utama
    ├── A01-task-ui-tombol-export.md             # Track A (Frontend Architect)
    ├── B01-task-endpoint-export-service.md      # Track B (Backend Engineer)
    └── C01-task-verifikasi-export.md            # Track C (Lead Verifier)
```

---

## 3. Aturan Keamanan & Isolasi

### A. Strict File Boundary
- **Track A (`Axx`)** hanya boleh mengubah file frontend (`resources/views/**`, `resources/js/**`, `resources/css/**`, `src/components/**`, dll.).
- **Track B (`Bxx`)** hanya boleh mengubah file backend (`app/**`, `routes/**`, `database/**`, `tests/**`, dll.).
- **Track C (`Cxx`)** dijalankan setelah seluruh Track A & B di topik yang sama selesai untuk melakukan integrasi, formatting/linting, dan verifikasi end-to-end.

### B. Day-Wide Globally Unique Task IDs
Jika dalam satu hari Anda membuat beberapa improvement di folder tanggal yang sama, penomoran `Axx`, `Bxx`, dan `Cxx` **melanjutkan angka tertinggi sebelumnya** (tidak pernah reset ke `A01`). Ini menjamin perintah `/do A03` selalu akurat 100%.

### C. Multi-Terminal Concurrency Guard
Jika Anda membuka 2 terminal sekaligus dan menjalankan `/do`:
- Terminal 1 mengklaim `A01` & `B01` dengan membuat `tasks/.locks/A01.lock` dan mengubah status menjadi `🔵 IN PROGRESS`.
- Terminal 2 otomatis melewati task yang terkunci dan mengambil `A02` & `B02`.

### D. Post-Test Data Cleanup
Semua data dummy yang dibuat selama pengujian di Track B atau Track C **wajib dihapus kembali berdasarkan ID spesifiknya** setelah pengujian lulus, tanpa menyentuh data eksisting lainnya.

---

## 4. Ringkasan Perintah

| Perintah | Keterangan |
| :--- | :--- |
| `/notes add <catatan>` | Tambah catatan mentah baru ke `.imdo/notes.json` |
| `/notes list` | Tampilkan semua catatan mentah dan status triase |
| `/discuss <Nxx|topik>` | Analisis + buat pertanyaan opsi jawaban (`A/B/C`) di `.imdo/discussions.json` |
| `/improvements <Dxx|topik>` | Membuat PRD, Master Tracker, dan Sub-Tasks dari opsi terpilih |
| `/list-tasks` | Melihat notes, opsi menunggu user, worker roster, dan daftar task aktif |
| `/do` | Menjalankan pasangan Track A + B berikutnya pada topik aktif pertama |
| `/do <topik>` | Menjalankan pasangan berikutnya khusus untuk topik tertentu (mis. `/do auth`) |
| `/do <task-id>` | Menjalankan 1 task spesifik saja secara terisolasi (mis. `/do A02`) |
| `/deployer` | Mengaktifkan agen Deployer untuk pre-flight check & memilih mode rilis |
| `/release` | Bersihkan `docs/improvements/` (notes aktif aman) & update `CHANGELOG.md` |
| `/release-publish` | `/release` + bump versi child (`v2.x` → `v2.(x+1)`), commit, tag & push |
| `/release-publish-mayor` | `/release` + bump versi parent (`v2.x` → `v3.0`), commit, tag & push |
