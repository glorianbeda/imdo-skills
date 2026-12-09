# Agent Guidelines & Dual-Track Workflow Standard

## 1. Automated Improvements Workflow (`/discuss`, `/improvements`, `/list-tasks`, `/do`)

Setiap kali pengguna meminta analisis fitur, perbaikan terstruktur, atau peningkatan sistem:

1. **`/discuss <topik>`**:
   - Gunakan persona **Lead System Analyst** sebelum menulis kode.
   - Hasilkan analisis terstruktur (Objective & Scope, FR/NFR, Sequence Diagram Mermaid, Architectural Footprint, Edge Cases, Trade-Offs, dan Pertanyaan Klarifikasi).
2. **`/improvements <topik>`**:
   - Buat folder berbasis tanggal: `docs/improvements/YYYY-MM-DD_improvements/`.
   - Susun PRD (`01-<topic-slug>-prd.md`), Master Tracker (`tasks/00-master-tracker-<topic-slug>.md`), dan Sub-Tasks terpisah di `tasks/`.
   - **Day-Wide Unique Task IDs**: Selalu pindai task eksisting di hari yang sama dan lanjutkan penomoran secara monotonik (`A01`, `A02`..., `B01`, `B02`..., `C01`, `C02`...). Dilarang mereset nomor dalam hari yang sama.
   - **Dual-Track Isolation**:
     - **Track A (Frontend)**: Hanya menyentuh file frontend/UI, menerapkan standar `ui-ux-pro-max`, dan menghindari native browser dialogs.
     - **Track B (Backend)**: Hanya menyentuh file backend/database/routes/tests dengan arsitektur bersih (Slim Controller, Validation, Domain Service).
     - **Track C (Verification)**: Pengujian terintegrasi, linting/formatting, zero-regression check, dan pembersihan data uji pasca-test.
3. **`/list-tasks`**:
   - Tampilkan status seluruh task aktif (`🟡 PENDING`, `🔵 IN PROGRESS`, `🟢 COMPLETED`) menggunakan natural numeric sort.
4. **`/do` / `/do <topic>` / `/do <task-id>`**:
   - Eksekusi task step-by-step secara paralel (**Track A** + **Track B** bersamaan via subagent) dalam batasan topik Master Tracker yang sama (**Topic-First Boundary**).
   - Terapkan atomic lock (`tasks/.locks/<task-id>.lock`) dan status `🔵 IN PROGRESS` sebelum edit kode, lalu ubah menjadi `🟢 COMPLETED` dan hapus lock setelah selesai.
   - Setelah Track A & B pada satu topik tuntas, jalankan Track C hingga Master Tracker berstatus `🟢 ALL TASKS COMPLETED`.
5. **`/release`, `/release-publish`, `/release-publish-mayor`**:
   - Ekstrak perubahan dari `docs/` sesuai tanggal ke `CHANGELOG.md` (menyesuaikan repo Frontend, Backend, atau Monorepo), hapus `docs/`, dan pastikan `CHANGELOG.md` tidak ter-ignore dan ter-track di git.
   - `/release-publish` menaikkan versi child (`v2.x` → `v2.(x+1)`), sedangkan `/release-publish-mayor` menaikkan versi parent (`v2.x` → `v3.0`).

## 2. Post-Test Data Cleanup & Safety Protocol
- Setiap data dummy/uji yang dibuat saat verifikasi **WAJIB DIHAPUS** segera setelah test lulus, hanya menargetkan ID/path spesifik yang dibuat oleh test (`whereIn('id', $testIds)`).
- Dilarang keras melakukan `truncate` atau bulk delete tanpa filter ID eksplisit.

## 3. Test Hygiene & Zero-Proliferation Policy (Multi-Stack)
- **1 Domain / Modul = 1 File Test (`Append-First`)**: Sebelum membuat file test baru, cek direktori test proyek. Jika file test untuk domain/modul tersebut sudah ada, **WAJIB tambahkan test case baru di file tersebut** (`append`) dan dilarang membuat file test baru per task/bugfix.
- **No UI-Cosmetic Tests**: Dilarang membuat unit/feature test untuk perubahan CSS, styling, layout, atau markup statis murni. Verifikasi UI cukup melalui build/typecheck/linter dan cek visual.
- **Core / Critical Suite Gate**: Fokuskan automated test pada business logic, auth/security, payment/concurrency, API contract, dan migrasi data. Jalankan suite inti proyek sesuai tech stack sebelum menandai task selesai.
