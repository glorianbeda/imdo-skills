---
name: release
description: Automated release & changelog generator. Activates when the user types `/release`, `/release-publish`, `/release-publish-mayor`, or asks to generate a changelog, clean up `docs/`, or publish a new version. Extracts changes from `docs/improvements/` (and `docs/`) grouped by date, formats `CHANGELOG.md` for Frontend, Backend, or Monorepo, deletes `docs/`, ensures `CHANGELOG.md` is tracked in git, and handles minor (`v2.x`) or major (`v3.0`) version bumps.
---

# /release - Changelog Generator, Docs Cleanup & Version Publisher

Skill ini mengotomatiskan proses rilis proyek: mengekstrak seluruh catatan perubahan dari `docs/` (termasuk `docs/improvements/`), menyusunnya menjadi `CHANGELOG.md` sesuai tanggal dan topologi repositori (**Frontend**, **Backend**, atau **Monorepo**), menghapus folder `docs/`, memastikan `CHANGELOG.md` muncul dan ter-track di repositori, serta mengelola versioning saat `/release-publish` atau `/release-publish-mayor` dijalankan.

---

## 1. Mode Perintah (Command Modes)

| Perintah | Mode | Perilaku Versioning |
| :--- | :--- | :--- |
| `/release` | **Prepare Release** | Ekstrak `docs/` → update `CHANGELOG.md` (section `[Unreleased]` / tanggal hari ini) → hapus `docs/` → pastikan `CHANGELOG.md` ter-track di Git. Tanpa membuat tag versi baru. |
| `/release-publish` | **Minor / Child Publish** | Menjalankan seluruh alur `/release`, lalu menaikkan **versi child (`x`)** pada format `v<MAJOR>.<MINOR>` (contoh: `v2.0` → `v2.1`, `v2.1` → `v2.2`), update `CHANGELOG.md`, commit, buat git tag, dan push ke repo. |
| `/release-publish-mayor` | **Major / Parent Publish** | Menjalankan seluruh alur `/release`, lalu menaikkan **versi parent (`MAJOR`)** dan mereset child ke `0` (contoh: `v2.4` → `v3.0`, `v1.2` → `v2.0`), update `CHANGELOG.md`, commit, buat git tag, dan push ke repo. |

> **Catatan**: Jika belum ada tag versi sebelumnya di repo, versi awal dimulai dari `v1.0` (atau mengikuti versi yang ada di `CHANGELOG.md` / manifest proyek). Jika proyek sudah memakai semver 3-segmen (`v2.1.0`), pertahankan konsistensi: `/release-publish` menaikkan minor (`v2.2.0`) dan `/release-publish-mayor` menaikkan major (`v3.0.0`).

---

## 2. Execution Protocol

### Step 1: Deteksi Topologi Repositori (Frontend / Backend / Monorepo)
Periksa struktur direktori root proyek untuk menentukan target dan format `CHANGELOG.md`:

1. **Monorepo**:
   - Ciri: Terdapat direktori terpisah untuk frontend & backend (misal `frontend/` + `backend/`, `apps/web` + `apps/api`, `client/` + `server/`, `packages/*`), atau file workspace (`pnpm-workspace.yaml`, `turbo.json`, `lerna.json`), atau proyek fullstack gabungan (`composer.json` + `package.json`).
   - Target: **`CHANGELOG.md` di root repositori** (sebagai single source of truth di repo). Jika sub-folder (`frontend/CHANGELOG.md` atau `backend/CHANGELOG.md`) sudah ada sebelumnya, sinkronkan juga masing-masing bagiannya.
   - Kategori di dalam changelog: pisahkan jelas antara `### 🎨 Frontend`, `### ⚙️ Backend`, dan `### 🧪 Verification & Infra`.
2. **Frontend-Only Repo**:
   - Ciri: Hanya memiliki stack frontend (`package.json` dengan React/Next/Vue/Nuxt/Vite/Svelte/Angular, `src/`, tanpa backend API/database).
   - Target: **`CHANGELOG.md` di root repositori Frontend**.
   - Fokus entri: Perubahan UI, komponen, state management, styling, dan perbaikan bug frontend (terutama dari Track A & C).
3. **Backend-Only Repo**:
   - Ciri: Hanya memiliki stack backend (`composer.json`/Laravel, `go.mod`, `pyproject.toml`/`requirements.txt`, Express/NestJS API, `app/`, `routes/`, `database/`).
   - Target: **`CHANGELOG.md` di root repositori Backend**.
   - Fokus entri: Perubahan endpoint API, domain service, skema database/migrasi, queue, dan pengujian backend (terutama dari Track B & C).

---

### Step 2: Kumpulkan & Ekstrak Data Perubahan dari `docs/` (Sesuai Tanggal)
1. Pindai folder `docs/` (khususnya `docs/improvements/YYYY-MM-DD_improvements/` beserta `*-prd.md`, `tasks/00-master-tracker-*.md`, dan file task `Axx`, `Bxx`, `Cxx`).
2. Jika terdapat file dokumentasi lain di dalam `docs/`, baca ringkasannya agar tidak ada informasi fitur/perubahan yang hilang sebelum `docs/` dihapus.
3. Jika folder `docs/` kosong atau tidak ditemukan, fallback ke `git log` sejak tag rilis terakhir (`git log <last-tag>..HEAD --oneline`) yang dikelompokkan berdasarkan tanggal commit (`YYYY-MM-DD`).
4. **Pengelompokan Tanggal**:
   - Ambil tanggal dari nama folder `YYYY-MM-DD_improvements` (atau tanggal pembuatan/commit).
   - Gunakan tanggal lokal hari ini (`YYYY-MM-DD`) untuk header rilis saat `/release-publish` atau `/release-publish-mayor`.
   - Kelompokkan perubahan secara kronologis (tanggal terbaru di paling atas).

---

### Step 3: Susun / Perbarui `CHANGELOG.md`

#### 🚫 Aturan Wajib Gaya Bahasa Release Notes (General & Non-Teknis)
Setiap entri di `CHANGELOG.md` (dan catatan rilis Git/tag) **WAJIB ditulis dengan bahasa umum yang mudah dipahami pengguna/tim non-teknis**:
- **Fokus pada dampak & manfaat**: jelaskan *apa yang ditambah*, *apa yang diperbaiki*, atau *apa yang ditingkatkan*, bukan *bagaimana kode diubah*.
- **DILARANG menyebut detail teknis internal**:
  - ❌ Nama/path file (`app/Http/...`, `src/components/Modal.tsx`, `view_dashboard.js`)
  - ❌ Nama fungsi, class, method, variable, kolom DB, regex, atau nomor baris
  - ❌ ID task/PRD mentah (`A01`, `B03`, `D02`, `01-export-prd.md`) atau istilah refaktor internal kecuali benar-benar relevan bagi pengguna
- **Contoh perbandingan**:
  - ❌ *Buruk*: `Perbaikan pada file app/Services/ExportService.php dan src/components/ExportModal.tsx (A02/B01) untuk menambahkan try/catch dan debounce.`
  - ✅ *Benar*: `Ekspor laporan kini lebih stabil saat menangani data berukuran besar dan mencegah unduhan ganda ketika tombol diklik berulang kali.`
  - ❌ *Buruk*: `Update view_workers.js untuk filter array by activeMachine.`
  - ✅ *Benar*: `Daftar worker aktif kini lebih rapi dan otomatis menyesuaikan mesin yang sedang dipilih.`

1. Jika `CHANGELOG.md` belum ada, buat file baru di root repositori dengan header standar:
   ```markdown
   # Changelog

   Semua perubahan penting pada proyek ini dicatat di file ini.
   ```
2. Jika `CHANGELOG.md` sudah ada, sisipkan entri baru **tepat di bawah header** (urutan terbaru di atas) tanpa menghapus riwayat rilis sebelumnya.
3. Jika sebelumnya sudah ada section `## [Unreleased]`, gabungkan atau promosikan section tersebut menjadi versi baru saat `/release-publish` atau `/release-publish-mayor`.
4. Gunakan format berikut:

   **Format untuk Monorepo:**
   ```markdown
   ## [v2.1] - 2026-12-08

   ### 🎨 Frontend
   - **Ekspor Laporan Lebih Praktis**: Kini tersedia tombol ekspor langsung dengan filter periode dan indikator proses.

   ### ⚙️ Backend
   - **Unduhan Data Lebih Stabil**: Proses pembuatan laporan kini lebih cepat dan tahan terhadap lonjakan ukuran data.

   ### 🧪 Verification & Infra
   - Peningkatan keandalan sistem dan pengecekan menyeluruh sebelum rilis.
   ```

   **Format untuk Frontend-Only / Backend-Only:**
   ```markdown
   ## [v2.1] - 2026-12-08

   ### ✨ Added
   - Deskripsi singkat fitur baru yang langsung dirasakan pengguna.

   ### 🔄 Changed
   - Deskripsi peningkatan alur atau tampilan tanpa menyebut detail file/kode.

   ### 🐛 Fixed
   - Deskripsi masalah yang diperbaiki dalam bahasa umum.
   ```
   *(Untuk `/release` tanpa publish, gunakan `## [Unreleased] - YYYY-MM-DD`.)*

---

### Step 4: Bersihkan HANYA Topik yang Sudah 100% Selesai (Lindungi Task Pending & Notes Aktif!)
1. Pastikan seluruh poin dari topik yang **100% selesai (`🟢 ALL TASKS COMPLETED`)** sudah tertulis rapi di `CHANGELOG.md`.
2. **ATURAN PROTEKSI MUTLAK — DILARANG menghapus task yang belum dikerjakan / belum selesai**:
   - Periksa **setiap** `tasks/00-master-tracker-<slug>.md` di **seluruh** folder `docs/improvements/*_improvements/` satu per satu:
     - ✅ **BOLEH dihapus & dimasukkan ke `CHANGELOG.md`**: hanya topik yang **seluruh** task-nya (`Axx`, `Bxx`, dan `Cxx`) sudah berstatus `🟢 COMPLETED` (`ALL TASKS COMPLETED`) secara konsisten di file task & Master Tracker, tanpa lock `.locks/`, tanpa claim aktif/blocked/interrupted di `.imdo/claims.json`, dan tanpa konflik `open`. Hapus hanya file PRD `<n>-<slug>-prd.md`, `tasks/00-master-tracker-<slug>.md`, dan file sub-task milik topik tersebut.
     - ⛔ **WAJIB DIPERTAHANKAN (JANGAN dihapus & JANGAN dimasukkan ke `CHANGELOG.md`)**: seluruh PRD, Master Tracker, dan sub-task milik topik yang **masih memiliki** task `🟡 PENDING`, `🔵 IN PROGRESS`, `⛔ BLOCKED`, `⚠️ INTERRUPTED`, mismatch status, atau claim belum `released` (termasuk task yang masih di tahap `/improvements` dan belum disentuh sama sekali!).
   - **Folder `docs/improvements/YYYY-MM-DD_improvements/`** hanya boleh dihapus bila sudah kosong (seluruh topik di dalamnya sudah selesai dirilis).
   - **Hapus `docs/discussions/<file>.md`** hanya untuk topik yang seluruh task-nya sudah dirilis.
   - **PERTAHANKAN** `docs/notes/` dan `.imdo/notes.json` yang masih berstatus `raw`, `discussing`, `decided`, atau `planned` (yang task-nya belum tuntas), serta `.imdo/workers.json`, `.imdo/claims.json` aktif, dan `.imdo/state.json`.
   - Jika tidak ada topik yang 100% selesai sama sekali, **batalkan penghapusan** dan laporkan ke user daftar task yang masih `PENDING` / `IN PROGRESS`.
3. Perbarui `.imdo/state.json` (jika ada): catat `current_version`, tambahkan entry baru ke `releases`. **WAJIB reset `.imdo/workers.json`**: untuk setiap worker yang `current_task`-nya termasuk topik yang baru dirilis (atau tidak punya file/lock/claim aktif lagi), ubah menjadi `status: "idle", current_task: null, current_title: null` agar Harness tidak memunculkan kembali task hantu setelah file markdown dihapus. Bersihkan entri `done` dan `planned` **milik topik yang baru dirilis** dari `.imdo/notes.json` (serta diskusi `planned` terkait di `.imdo/discussions.json` dan file lampirannya di `.imdo/attachments/`), sambil **tetap mempertahankan** note `raw`/`discussing`/`decided` yang belum masuk rilis.
4. Verifikasi dengan `ls` bahwa artefak topik selesai sudah bersih, task yang masih `PENDING` / `IN PROGRESS` tetap utuh 100%, dan `CHANGELOG.md` tersimpan rapi.

---

### Step 5: Pastikan `CHANGELOG.md` Muncul & Ter-track di Repositori
Agar `CHANGELOG.md` pasti muncul di repositori (GitHub/GitLab/Bitbucket):
1. **Cek `.gitignore`**:
   - Periksa `.gitignore` apakah ada pola yang mengabaikan `CHANGELOG.md` atau `*.md`.
   - Jika ada yang memblokir `CHANGELOG.md`, tambahkan pengecualian `!CHANGELOG.md` di `.gitignore`.
2. **Stage Perubahan**:
   - Jalankan `git add CHANGELOG.md` serta stage penghapusan `docs/` (`git add -A docs/`).
   - Verifikasi via `git status --short` bahwa `CHANGELOG.md` berstatus `A` (Added) atau `M` (Modified) dan tidak berstatus ignored.

---

### Step 6: Versioning, Commit, Tag & Push (Khusus `/release-publish` & `/release-publish-mayor`)
Lewati langkah ini jika user hanya menjalankan `/release` (cukup tampilkan ringkasan perubahan yang sudah di-stage).

Jika user menjalankan **`/release-publish`** atau **`/release-publish-mayor`**:

1. **Hitung Versi Baru**:
   - Cek tag git terbaru dengan: `git tag --sort=-v:refname | head -n 1` (dan cek juga versi tertinggi di `CHANGELOG.md`).
   - Parse versi saat ini `v<MAJOR>.<MINOR>` (contoh: `v2.3` → `MAJOR=2`, `MINOR=3`).
   - **Jika `/release-publish`** (biasa):
     - `NEW_VERSION = v<MAJOR>.<MINOR + 1>` (contoh: `v2.3` → `v2.4`).
   - **Jika `/release-publish-mayor`** (parent/mayor):
     - `NEW_VERSION = v<MAJOR + 1>.0` (contoh: `v2.3` → `v3.0`).
2. **Sinkronkan Manifest Proyek (Jika Ada)**:
   - Jika terdapat `package.json` / `composer.json` / `pyproject.toml` yang memiliki field `"version"`, perbarui field version-nya agar selaras dengan rilis baru (misal `2.4.0` atau `3.0.0`) dan `git add` file tersebut.
3. **Commit & Git Tag**:
   - Jalankan commit:
     ```bash
     git commit -m "chore(release): release <NEW_VERSION>"
     ```
   - Buat annotated tag:
     ```bash
     git tag -a <NEW_VERSION> -m "Release <NEW_VERSION>"
     ```
4. **Push ke Remote Repository**:
   - Cek apakah remote `origin` tersedia (`git remote get-url origin`).
   - Jika remote tersedia, push branch aktif dan tag baru agar `CHANGELOG.md` dan rilis langsung muncul di repo:
     ```bash
     git push origin HEAD
     git push origin <NEW_VERSION>
     ```
   - Jika push ditolak atau tidak ada remote, laporkan error secara jelas kepada user tanpa melakukan force-push.

---

## 3. Ringkasan Output ke User

Setelah selesai, laporkan secara ringkas:
1. **Topologi Terdeteksi**: `Monorepo` / `Frontend` / `Backend`.
2. **File Changelog**: Link ke [CHANGELOG.md](file:///CHANGELOG.md) beserta tanggal & versi (`Unreleased` atau `vX.Y`).
3. **Pembersihan Docs**: Konfirmasi folder `docs/` telah dihapus setelah dirangkum.
4. **Status Git & Repo**: Status `git status`, tag versi yang dibuat (jika publish), dan hasil push ke remote.
