# 📖 Panduan Lengkap Dual-Track Improvements Workflow

Dokumen ini menjelaskan cara kerja **Dual-Track Improvements Workflow** secara detail agar Anda dan tim dapat berkolaborasi dengan AI Agent secara terstruktur, aman dari konflik file, dan minim *rework*.

---

## 1. Filosofi Utama

1. **Think Before Coding (`/discuss`)**: Jangan langsung menyuruh AI menulis kode untuk fitur kompleks. Bedah dulu masalah, edge case, dan dampaknya ke arsitektur.
2. **Decoupled Dual-Track (`/improvements`)**: Pecah pekerjaan menjadi **Track A (Frontend)** dan **Track B (Backend)** dengan *Kontrak Antarmuka* (API schema + component props) yang jelas di Master Tracker, sehingga dua subagent bisa bekerja bersamaan tanpa saling menimpa file.
3. **Topic-First & Step-by-Step (`/do`)**: Eksekusi satu topik sampai tuntas (`Track A + Track B → Track C`) sebelum melompat ke topik berikutnya. Berhenti setiap selesai satu batch agar developer bisa me-review diff.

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
| `/discuss <topik>` | Memulai sesi analisis dengan Lead System Analyst |
| `/improvements <topik>` | Membuat PRD, Master Tracker, dan semua Sub-Tasks |
| `/list-tasks` | Melihat tabel seluruh task aktif dan progresnya |
| `/do` | Menjalankan pasangan Track A + B berikutnya pada topik aktif pertama |
| `/do <topik>` | Menjalankan pasangan berikutnya khusus untuk topik tertentu (mis. `/do auth`) |
| `/do <task-id>` | Menjalankan 1 task spesifik saja secara terisolasi (mis. `/do A02`) |
| `/release` | Menghapus `docs/` dan merangkum perubahan sesuai tanggal ke `CHANGELOG.md` (Frontend / Backend / Monorepo) |
| `/release-publish` | Menjalankan `/release` + membuat versi baru child (`v2.x` → `v2.(x+1)`), commit, tag & push |
| `/release-publish-mayor` | Menjalankan `/release` + membuat versi baru parent (`v2.x` → `v3.0`), commit, tag & push |
