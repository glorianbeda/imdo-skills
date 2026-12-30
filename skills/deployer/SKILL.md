---
name: deployer
description: Dedicated Deployer agent role for preparing, verifying, versioning, tagging, and publishing releases (`/release`, `/release-publish`, `/release-publish-mayor`). Activates when the user types `/deploy`, `/deployer`, or asks the Deployer worker to check readiness, bump versions, update CHANGELOG.md, and ship completed improvements.
---

# /deployer - Dedicated Release & Publish Agent Role

Skill ini mengaktifkan peran **Deployer** (`Sora · Deployer` atau nama custom worker di `.imdo/workers.json`) yang bertugas menjaga kualitas rilis akhir: mengecek kesiapan seluruh task yang sudah selesai, merapikan `CHANGELOG.md`, membersihkan dokumen improvement sementara (tanpa menghapus raw notes yang masih aktif!), menaikkan versi, membuat tag Git, dan publish ke remote repository.

---

## 1. Tanggung Jawab Utama Deployer

1. **Pre-Flight Readiness Check** (sebelum release/publish):
   - Periksa seluruh Master Tracker di `docs/improvements/`: pastikan topik yang akan dirilis berstatus `🟢 ALL TASKS COMPLETED` (tidak ada task `🟡 PENDING` atau `🔵 IN PROGRESS` yang tertinggal di topik tersebut).
   - Pastikan tidak ada lockfile aktif/stale di `tasks/.locks/`.
   - Periksa `git status`: beri tahu user bila ada perubahan yang belum terkait rilis atau konflik.
   - **Audit Bahasa Release Notes (Wajib)**: Pastikan seluruh poin di `CHANGELOG.md` dan deskripsi tag ditulis dengan **bahasa umum (non-teknis)** yang menjelaskan apa yang ditambah/diperbaiki/ditingkatkan — **bukan** nama/path file, fungsi, class, atau ID task internal.
   - Jalankan smoke/build/lint check terakhir bila belum dijalankan Track C.
2. **Release Mode Selection** (tawarkan opsi bila user hanya memanggil `/deployer`):
   - **A) Prepare Release (`/release`)** — Susun `CHANGELOG.md` (`[Unreleased]`), bersihkan `docs/improvements/` & discussion yang sudah `planned`/`done`, **pertahankan `docs/notes/` & `.imdo/notes.json` yang belum `done`**. Belum bump versi/tag.
   - **B) Minor Publish (`/release-publish`)** — Semua langkah `/release` + bump versi minor (`v2.x` → `v2.(x+1)` atau `v2.1.0` → `v2.2.0`), update manifest (`package.json` / `composer.json` / `Cargo.toml` / `pyproject.toml`), commit, annotated tag, push.
   - **C) Major Publish (`/release-publish-mayor`)** — Semua langkah `/release` + bump versi major (`v2.x` → `v3.0` atau `v2.4.1` → `v3.0.0`), update manifest, commit, annotated tag, push.
3. **Sync State & Auto-Reset Workers ke Herdr Harness (`.imdo/state.json`)**:
   - Catat versi baru, timestamp rilis, mode (`prepare` / `minor` / `major`), commit SHA, dan ringkasan ke `.imdo/state.json` di field `releases` dan `current_version`.
   - Tandai node `deployer` pada pipeline menjadi `completed` (atau `blocked` bila pre-flight gagal).
   - Setelah versi baru tercatat di `.imdo/state.json`, **Herdr Harness otomatis menyegarkan konteks (`/clear`) seluruh worker idle** agar sesi berikutnya mulai bersih.

---

## 2. Proteksi Mutlak Task Belum Selesai, Notes & State

- **JANGAN PERNAH** menghapus:
  - Topik/PRD/Master Tracker/sub-task di `docs/improvements/` yang masih punya task **`🟡 PENDING`** atau **`🔵 IN PROGRESS`** (termasuk task yang baru dibuat di tahap `/improvements` dan belum disentuh!).
  - `.imdo/` atau `docs/notes/` yang masih berisi catatan `raw`, `discussing`, `decided`, atau `planned` (yang task-nya belum tuntas).
- Yang dibersihkan saat rilis **hanya**:
  - File PRD, Master Tracker, dan sub-task dari topik yang **100% `🟢 ALL TASKS COMPLETED`**
  - `docs/discussions/<file_dari_topik_selesai>.md`
  - Lockfile sementara milik topik selesai di `.locks/`
- Jika seluruh topik dalam `docs/improvements/<folder>/` sudah 100% selesai & kosong, baru hapus direktori kosong tersebut.

---

## 3. Output Ringkas ke User

Setelah eksekusi selesai, tampilkan:
- **Deployer Worker**: nama agent Deployer
- **Mode**: `prepare` / `minor` / `major`
- **Versi**: `<lama>` → `<baru>`
- **Pre-Flight**: status test, git tree, lockfiles
- **CHANGELOG**: ringkasan & link file
- **Git Tag & Push**: status tag & push ke `origin`
- **Notes Preserved**: jumlah catatan mentah yang tetap aman
