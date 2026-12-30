# Agent Guidelines & Dual-Track Workflow Standard

## 1. Automated Improvements Workflow (`/notes`, `/discuss`, `/improvements`, `/list-tasks`, `/do`, `/deployer`)

Setiap kali pengguna meminta pencatatan ide, analisis fitur, perbaikan terstruktur, atau rilis sistem:

0. **`/notes add <catatan>` / `/notes list`**:
   - Simpan catatan mentah ke `.imdo/notes.json` (status `raw` → `discussing` → `decided` → `planned` → `done`).
1. **`/discuss <Nxx|topik>`**:
   - Gunakan persona **Lead System Analyst** sebelum menulis kode.
   - Wajib menghasilkan **pertanyaan berbasis opsi jawaban (`A` / `B` / `C`, dengan 1 `(Recommended)`)** dan simpan ke `.imdo/discussions.json` serta `docs/discussions/` agar bisa dipilih lewat CLI maupun **Herdr Harness**.
2. **`/improvements <Dxx|topik>`**:
   - Wajib membaca semua opsi `selected` dari `.imdo/discussions.json` dan menerapkannya ke spesifikasi PRD & tasks.
   - Buat folder berbasis tanggal: `docs/improvements/YYYY-MM-DD_improvements/`.
   - Susun PRD (`01-<topic-slug>-prd.md`), Master Tracker (`tasks/00-master-tracker-<topic-slug>.md`), dan Sub-Tasks terpisah di `tasks/`.
   - **Day-Wide Unique Task IDs**: Selalu pindai task eksisting di hari yang sama dan lanjutkan penomoran secara monotonik (`A01`, `A02`..., `B01`, `B02`..., `C01`, `C02`...). Dilarang mereset nomor dalam hari yang sama.
   - **Dual-Track Isolation**:
     - **Track A (Frontend)**: Hanya menyentuh file frontend/UI, menerapkan standar `ui-ux-pro-max`, dan menghindari native browser dialogs.
     - **Track B (Backend)**: Hanya menyentuh file backend/database/routes/tests dengan arsitektur bersih (Slim Controller, Validation, Domain Service).
     - **Track C (Verification)**: Pengujian terintegrasi, linting/formatting, zero-regression check, dan pembersihan data uji pasca-test.
3. **`/list-tasks`**:
   - Tampilkan ringkasan notes, diskusi yang menunggu pilihan, worker roster, lock/stale lock, unreleased `.imdo/claims.json`, dan status seluruh task aktif lintas **semua** folder `docs/improvements/*_improvements/` (`🟡 PENDING`, `🔵 IN PROGRESS`, `⛔ BLOCKED`, `⚠️ INTERRUPTED`, `🟢 COMPLETED`) menggunakan natural numeric sort.
4. **`/do` / `/do <topic>` / `/do <task-id>`**:
   - Eksekusi task step-by-step secara paralel (**Track A** + **Track B** bersamaan via subagent) dalam batasan topik Master Tracker yang sama (**Topic-First Boundary**).
   - Terapkan atomic lock (`tasks/.locks/<task-id>.lock`), sync worker status ke `.imdo/state.json`, dan status `🔵 IN PROGRESS` sebelum edit kode. **Strict Completion Gate**: HANYA ubah menjadi `🟢 COMPLETED` dan lepas lock/claim setelah seluruh acceptance criteria & verifikasi benar-benar lulus tanpa blocker. Jika terhalang/terputus/gagal, WAJIB tandai `⛔ BLOCKED` atau `⚠️ INTERRUPTED` (dengan `**Blocker**: ...`) agar tetap muncul di tasks/Kanban.
   - Untuk perbaikan ad-hoc / manual di luar `/do <id>` (mis. *"coba perbaiki"*), tautkan claim di `.imdo/claims.json` ke `task_id` terkait atau `ADHOC-<slug>` (`status: "active"`) dan jangan dilepas sebelum terverifikasi selesai.
   - **Zero Ghost Tracker Rows**: Jika file task dihapus/digabung/digantikan task lain, **WAJIB** sekaligus perbarui barisnya di Master Tracker menjadi `⚪ REMOVED` atau `🟢 COMPLETED (via <ID>)` agar tidak terus muncul sebagai `PENDING` tanpa file.
   - **Verifier Auto-Spawn Follow-Up Tasks**: Jika **Track C (Verifier)** menemukan perbaikan/tambahan yang harus dikerjakan Track A atau Track B, **WAJIB** langsung membuat file task baru (`Axx`/`Bxx`) dengan `- **Source Verifier Task**: <Cxx>` & `- **Status**: \`🟡 PENDING\``, mendaftarkannya ke Master Tracker, menandai `<Cxx>` `⛔ BLOCKED` (`**Blocker**: Menunggu <newID>`), dan melepas lock `<Cxx>.lock` agar Herdr Harness otomatis menugaskan worker terkait. Setelah follow-up selesai, kembalikan `<Cxx>` ke `🟡 PENDING` untuk re-verify.
   - Setelah Track A & B pada satu topik tuntas, jalankan Track C hingga Master Tracker berstatus `🟢 ALL TASKS COMPLETED`.
5. **`/deployer`, `/release`, `/release-publish`, `/release-publish-mayor`**:
   - Gunakan peran **Deployer** untuk pre-flight check, ekstrak perubahan **hanya dari topik yang 100% selesai** sesuai tanggal ke `CHANGELOG.md`, bersihkan dokumen topik selesai (**WAJIB lindungi semua task `PENDING`/`IN PROGRESS`, `.imdo/notes.json`, & catatan aktif!**), sinkronkan versi ke `.imdo/state.json`, dan pastikan `CHANGELOG.md` ter-track di git.
   - **Bahasa Release Notes**: Tulis `CHANGELOG.md` dalam bahasa umum yang menjelaskan apa yang ditambah/diperbaiki/ditingkatkan — **dilarang** mencantumkan nama/path file, nama fungsi/class, atau ID task mentah.
   - `/release-publish` menaikkan versi child (`v2.x` → `v2.(x+1)`), sedangkan `/release-publish-mayor` menaikkan versi parent (`v2.x` → `v3.0`).

## 2. Post-Test Data Cleanup & Safety Protocol
- Setiap data dummy/uji yang dibuat saat verifikasi **WAJIB DIHAPUS** segera setelah test lulus, hanya menargetkan ID/path spesifik yang dibuat oleh test (`whereIn('id', $testIds)`).
- Dilarang keras melakukan `truncate` atau bulk delete tanpa filter ID eksplisit.

## 3. Test Hygiene & Zero-Proliferation Policy (Multi-Stack)
- **1 Domain / Modul = 1 File Test (`Append-First`)**: Sebelum membuat file test baru, cek direktori test proyek. Jika file test untuk domain/modul tersebut sudah ada, **WAJIB tambahkan test case baru di file tersebut** (`append`) dan dilarang membuat file test baru per task/bugfix.
- **No UI-Cosmetic Tests**: Dilarang membuat unit/feature test untuk perubahan CSS, styling, layout, atau markup statis murni. Verifikasi UI cukup melalui build/typecheck/linter dan cek visual.
- **Core / Critical Suite Gate**: Fokuskan automated test pada business logic, auth/security, payment/concurrency, API contract, dan migrasi data. Jalankan suite inti proyek sesuai tech stack sebelum menandai task selesai.

## 4. Inter-Worker Coordination & Conflict Guard
- Sebelum mengedit file, periksa `.imdo/claims.json` dan `tasks/.locks/`.
- **Dilarang menimpa file yang sedang diklaim worker lain**. Jika terjadi bentrokan/overlap: tunggu (`blocked`), catat konflik ke `.imdo/conflicts.json`, dan kirim notifikasi/opsi penyelesaian (`WAIT` / `SPLIT` / `MERGE`) ke user untuk bahan `/discuss`.
- Lepaskan klaim file dan lockfile segera setelah task selesai (`🟢 COMPLETED`).
