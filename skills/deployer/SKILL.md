---
name: deployer
description: Dedicated Deployer agent role for preparing, verifying, versioning, tagging, and publishing releases (`/release`, `/release-publish`, `/release-publish-mayor`). Activates when the user types `/deploy`, `/deployer`, or asks the Deployer worker to check readiness, bump versions, update CHANGELOG.md, and ship completed improvements.
---

# /deployer - Dedicated Release & Publish Agent Role

Skill ini mengaktifkan peran **Deployer** (`Sora · Deployer` atau nama custom worker di `.imdo/workers.json`) yang bertugas menjaga kualitas rilis akhir: mengecek kesiapan seluruh task yang sudah selesai, merapikan `CHANGELOG.md`, membersihkan dokumen improvement sementara (tanpa menghapus raw notes yang masih aktif!), menaikkan versi, membuat tag Git, dan publish ke remote repository.

---

## 1. Tanggung Jawab Utama Deployer

1. **Pre-Flight Readiness Check** (sebelum release/publish):
   - Periksa **SELURUH** folder `docs/improvements/*_improvements/` (bukan hanya tanggal terbaru!): pastikan topik yang akan dirilis benar-benar berstatus `🟢 ALL TASKS COMPLETED` (tidak ada task `🟡 PENDING`, `🔵 IN PROGRESS`, `⛔ BLOCKED`, `⚠️ INTERRUPTED`, maupun mismatch status antara file task dan Master Tracker!).
   - Pastikan tidak ada lockfile aktif/stale di `tasks/.locks/` **dan** tidak ada claim belum `released` di `.imdo/claims.json` maupun konflik `open` di `.imdo/conflicts.json`.
   - **Periksa `.imdo/workers.json`**: Sebelum rilis, pastikan tidak ada worker yang sedang live mengerjakan task topik tersebut. Jika task di topik itu sudah 100% `🟢 COMPLETED` dan tidak ada lock/claim aktif, **WAJIB reset semua worker yang masih memegang `current_task` milik topik tersebut** menjadi `status: "idle", current_task: null, current_title: null` **SEBELUM** menghapus file task markdown — agar Harness tidak menyintesis balik task hantu (seperti `A01` yang sudah selesai)!
   - **HARD STOP Jika Belum 100% Selesai**: Bila masih ada task `PENDING`/`IN PROGRESS`/`BLOCKED`/`INTERRUPTED`, lock aktif, atau claim belum `released` pada topik yang hendak dirilis, **DILARANG** melanjutkan commit/tag/push/deploy sampai dibereskan atau dikonfirmasi eksplisit oleh user!
   - **DILARANG** menganggap proyek "bersih / siap rilis" bila `docs/improvements/` kosong sementara `.imdo/claims.json`, `.locks/`, atau worker masih menyimpan tugas belum tuntas (atau koneksi/pembacaan status gagal).
   - **Konfirmasi Wajib (Double Confirm)**: Sebelum menjalankan rilis, bump versi (`minor`/`major`), tag/push Git, atau deploy ke `DEV`/`PROD`, **WAJIB** tampilkan ringkasan target environment + mode + versi + status task/claim/lock dan minta konfirmasi eksplisit dari user terlebih dahulu (di Herdr Harness dijaga oleh popup 2-tahap `1/2 → 2/2`).
   - Periksa `git status`: beri tahu user bila ada perubahan yang belum terkait rilis atau konflik.
   - **Audit Bahasa Release Notes (Wajib)**: Pastikan seluruh poin di `CHANGELOG.md` dan deskripsi tag ditulis dengan **bahasa umum (non-teknis)** yang menjelaskan apa yang ditambah/diperbaiki/ditingkatkan — **bukan** nama/path file, fungsi, class, atau ID task internal.
   - Jalankan smoke/build/lint check terakhir bila belum dijalankan Track C.
2. **2-Axis Release Selection** — Pisahkan **Target Environment** dan **Release Bump** agar tidak bentrok:
   - **Axis 1 — Target Environment** (`[TARGET: DEV|PROD|NONE]`):
     - **`DEV`**: Deploy ke environment dev/staging (mis. `/deploy`, `/deploy-dev`, atau `./deploy-dev.sh`).
     - **`PROD`**: Deploy ke server produksi (mis. `/deploy-prod` atau `./deploy-prod.sh`).
     - **`NONE`**: Hanya urus rilis/changelog/versi tanpa deploy server.
   - **Axis 2 — Release Bump**:
     - **A) Prepare Release (`/release`)** — Susun `CHANGELOG.md` (`[Unreleased]`), bersihkan PRD/tracker/sub-task dari topik yang 100% `COMPLETED`, **pertahankan semua task `PENDING`/`IN PROGRESS` & `.imdo/notes.json` aktif**. Belum bump versi/tag — **default paling aman untuk `DEV`**.
     - **B) Minor Publish (`/release-publish`)** — Semua langkah `/release` + bump versi minor (`v2.x` → `v2.(x+1)` atau `v2.1.0` → `v2.2.0`), update manifest (`package.json` / `composer.json` / `Cargo.toml` / `pyproject.toml`), commit, annotated tag, push.
     - **C) Major Publish (`/release-publish-mayor`)** — Semua langkah `/release` + bump versi major (`v2.x` → `v3.0` atau `v2.4.1` → `v3.0.0`), update manifest, commit, annotated tag, push.
   - **Aturan Anti-Bentrok Versi `DEV` vs `PROD` (Wajib)**:
     - **`DEV` + `/release` (no bump)**: **JANGAN** menaikkan tag versi resmi `PROD`.
     - **`DEV` + `minor` / `major`**: Gunakan prerelease/suffix **`-dev`** (contoh: `v2.4-dev` / `v2.4.0-dev`) agar tag rilis resmi `PROD` (`v2.4` / `v2.4.0`) tidak pernah tertimpa atau loncat.
     - **`PROD` + `minor` / `major`**: Gunakan tag versi resmi (`vX.Y` / `vX.Y.Z`).
3. **Sync State & Auto-Reset Workers ke Herdr Harness (`.imdo/state.json`)**:
   - Catat versi baru, timestamp rilis, mode (`prepare` / `minor` / `major`), commit SHA, dan ringkasan ke `.imdo/state.json` di field `releases` dan `current_version`.
   - Tandai node `deployer` pada pipeline menjadi `completed` (atau `blocked` bila pre-flight gagal).
   - Setelah versi baru tercatat di `.imdo/state.json`, **Herdr Harness otomatis menyegarkan konteks (`/clear`) seluruh worker idle** agar sesi berikutnya mulai bersih.

---

## 2. Proteksi Mutlak Task Belum Selesai, Notes & State

- **JANGAN PERNAH** menghapus:
  - Topik/PRD/Master Tracker/sub-task di `docs/improvements/` yang masih punya task **`🟡 PENDING`**, **`🔵 IN PROGRESS`**, **`⛔ BLOCKED`**, atau **`⚠️ INTERRUPTED`** (termasuk task yang baru dibuat di tahap `/improvements`, task lama dari tanggal sebelumnya, dan task yang masih tertahan blocker!).
  - `.imdo/` atau `docs/notes/` yang masih berisi catatan `raw`, `discussing`, `decided`, atau `planned` (yang task-nya belum tuntas).
- Yang dibersihkan saat rilis **hanya**:
  - File PRD, Master Tracker, dan sub-task dari topik yang **100% `🟢 ALL TASKS COMPLETED`**
  - `docs/discussions/<file_dari_topik_selesai>.md`
  - Lockfile sementara milik topik selesai di `.locks/`
  - Entri `done` / `planned` milik topik selesai di `.imdo/notes.json`, diskusi `planned` terkait di `.imdo/discussions.json`, serta file lampiran gambarnya di `.imdo/attachments/` (note `raw`/`discussing`/`decided` yang belum masuk rilis tetap dipertahankan!)
- Jika seluruh topik dalam `docs/improvements/<folder>/` sudah 100% selesai & kosong, baru hapus direktori kosong tersebut.

---

## 3. Output Ringkas ke User

Setelah eksekusi selesai, tampilkan:
- **Deployer Worker**: nama agent Deployer
- **Target Env**: `DEV` / `PROD` / `NONE` (+ command yang dijalankan)
- **Mode**: `prepare` / `minor` / `major`
- **Versi**: `<lama>` → `<baru>`
- **Pre-Flight**: status test, git tree, lockfiles
- **CHANGELOG**: ringkasan & link file
- **Git Tag & Push**: status tag & push ke `origin`
- **Notes Preserved**: jumlah catatan mentah yang tetap aman
