---
name: list-tasks
description: Display and monitor notes, pending discussion decisions, worker roster, kanban status, and improvement tasks. Shows pending, in-progress, and completed tasks from the active Master Tracker with clickable links, track separation, and progress percentage.
---

# /list-tasks - Improvement Tasks, Notes & Workers Inspector

When the user types `/list-tasks`, "list task", or asks to "lihat task" / "tampilkan task", this skill reads `.imdo/` state files (`notes.json`, `discussions.json`, `workers.json`) and the active Master Tracker under `docs/improvements/` to present a complete status report.

---

## Execution Protocol

### Step 1: Discover ALL Unfinished Trackers, Locks, Claims & IMDO State
1. Baca (jika ada):
   - `.imdo/notes.json` → hitung catatan `raw`, `discussing`, `decided`, `planned`.
   - `.imdo/discussions.json` → daftar diskusi `awaiting_user` yang menunggu pilihan opsi jawaban.
   - `.imdo/workers.json` → daftar worker aktif beserta `name`, `role`, `track`, `status`, `current_task`.
   - `.imdo/claims.json` → **WAJIB periksa semua claim yang statusnya bukan `released`** (`active`, `blocked`, `interrupted`, `stale`).
   - `.imdo/conflicts.json` → daftar konflik `open` / `waiting`.
2. Scan **SEMUA** folder `docs/improvements/*_improvements/` (bukan hanya folder tanggal terbaru!) untuk memastikan tidak ada task belum selesai dari hari sebelumnya yang tersembunyi.
3. Pindai `tasks/.locks/*.lock` beserta umur filenya:
   - Lock `< 30 menit` → `🔵 IN PROGRESS`
   - Lock `> 30 menit` (**stale**) → **`⚠️ INTERRUPTED`** (kemungkinan putus koneksi / crash)
4. Locate seluruh Master Tracker (`tasks/00-master-tracker-*.md`) dan file task (`tasks/[ABC][0-9]*-*.md`).

### Step 2: Extract, Reconcile & Format Tasks
Read task markdown files in `tasks/` and sort per track using **Natural Numeric Sort** (`A01` < `A02` < ... < `A10`; `B01` < ...; `C01` < ...):
- **Task ID** (unique per day)
- **Task Name & Link**
- **Track** (`Track A` / `Track B` / `Track C`)
- **Status** (`🟡 PENDING`, `🔵 IN PROGRESS`, `⛔ BLOCKED`, `⚠️ INTERRUPTED`, `🟢 COMPLETED`)
- **Assignee / Worker**
- **Aturan Anti-Hilang & Strict Completion (Wajib)**:
  - Jika status di file task berbeda dengan Master Tracker (salah satu bukan `COMPLETED`), tampilkan sebagai **belum selesai** dan beri tanda mismatch.
  - Jika ada claim di `.imdo/claims.json` yang belum `released`, worker `current_task` non-idle, atau lock `.locks/*.lock` yang **tidak ada file task-nya** (mis. perbaikan ad-hoc seperti *"coba perbaiki"* atau file task hilang), **WAJIB tampilkan** di tabel sebagai baris tambahan (`claim` / `lock` / `worker`)!
  - **DILARANG** menyatakan "semua task selesai / kosong" selama masih ada folder belum tuntas, lockfile aktif/stale, claim belum `released`, konflik `open`, atau task `BLOCKED`/`INTERRUPTED`.

### Step 3: Present Markdown Report
```markdown
### 📋 Status IMDO Workflow & Tasks

**Notes Inbox**: X raw · Y discussing · Z decided
**Menunggu Pilihan User**: D01 (2 pertanyaan belum dijawab)
**Active Folders**: `docs/improvements/YYYY-MM-DD_improvements/` (+ folder lama yang belum selesai)
**Blockers / Recovery**: X blocked · Y interrupted/stale · Z unreleased claims
**Progress**: X / Y task selesai (Z%)

| Track | ID | Nama Task | Worker / Assignee | Status | Keterangan / Blocker |
|---|---|---|---|---|---|
| Track A | A01 | [Nama Task A](...) | Kael · Frontend | 🟡 PENDING | - |
| Track B | B01 | [Nama Task B](...) | Glo · Backend | ⛔ BLOCKED | Test gagal / menunggu fix |
| Track C | C01 | [Verifikasi](...) | Raka · Verifier | ⚠️ INTERRUPTED | Lock stale >30m / cek git diff |
| Claim | ADHOC-fix | Perbaikan manual | Raka | 🔵 IN PROGRESS | Claim belum released |
```

### Step 4: Suggest Action Commands
- `/notes add <catatan>` — simpan catatan mentah baru
- `/discuss <Nxx|topik>` — proses note jadi opsi keputusan `A/B/C`
- `/improvements <Dxx|topik>` — konversi keputusan jadi PRD & task dual-track
- `/do` / `/do <topic>` / `/do <ID>` — eksekusi task paralel
- `/deployer` / `/release-publish` — serahkan topik selesai ke Deployer untuk rilis & update versi
