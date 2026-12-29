---
name: list-tasks
description: Display and monitor notes, pending discussion decisions, worker roster, kanban status, and improvement tasks. Shows pending, in-progress, and completed tasks from the active Master Tracker with clickable links, track separation, and progress percentage.
---

# /list-tasks - Improvement Tasks, Notes & Workers Inspector

When the user types `/list-tasks`, "list task", or asks to "lihat task" / "tampilkan task", this skill reads `.imdo/` state files (`notes.json`, `discussions.json`, `workers.json`) and the active Master Tracker under `docs/improvements/` to present a complete status report.

---

## Execution Protocol

### Step 1: Discover Active Tracker & IMDO State
1. Baca (jika ada):
   - `.imdo/notes.json` → hitung catatan `raw`, `discussing`, `decided`, `planned`.
   - `.imdo/discussions.json` → daftar diskusi `awaiting_user` yang menunggu pilihan opsi jawaban.
   - `.imdo/workers.json` → daftar worker aktif beserta `name`, `role`, `track`, `status`, `current_task`.
2. Scan `docs/improvements/` untuk folder tanggal terbaru (`YYYY-MM-DD_improvements/`).
3. Locate the active Master Tracker file(s) (`tasks/00-master-tracker-*.md`).

### Step 2: Extract & Format Tasks
Read task markdown files in `tasks/` and sort per track using **Natural Numeric Sort** (`A01` < `A02` < ... < `A10`; `B01` < ...; `C01` < ...):
- **Task ID** (unique per day)
- **Task Name & Link**
- **Track** (`Track A` / `Track B` / `Track C`)
- **Status** (`🟡 PENDING`, `🔵 IN PROGRESS`, `🟢 COMPLETED`)
- **Assignee / Worker**

### Step 3: Present Markdown Report
```markdown
### 📋 Status IMDO Workflow & Tasks

**Notes Inbox**: X raw · Y discussing · Z decided
**Menunggu Pilihan User**: D01 (2 pertanyaan belum dijawab)
**Active Folder**: `docs/improvements/YYYY-MM-DD_improvements/`
**Progress**: X / Y task selesai (Z%)

| Track | ID | Nama Task | Worker / Assignee | Status |
|---|---|---|---|---|
| Track A | A01 | [Nama Task A](...) | Kael · Frontend | 🟡 PENDING |
| Track B | B01 | [Nama Task B](...) | Nora · Backend | 🔵 IN PROGRESS |
| Track C | C01 | [Verifikasi](...) | Raka · Verifier | 🟡 PENDING |
```

### Step 4: Suggest Action Commands
- `/notes add <catatan>` — simpan catatan mentah baru
- `/discuss <Nxx|topik>` — proses note jadi opsi keputusan `A/B/C`
- `/improvements <Dxx|topik>` — konversi keputusan jadi PRD & task dual-track
- `/do` / `/do <topic>` / `/do <ID>` — eksekusi task paralel
- `/deployer` / `/release-publish` — serahkan topik selesai ke Deployer untuk rilis & update versi
