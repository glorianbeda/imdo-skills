---
name: list-tasks
description: Display and monitor improvement tasks. Shows pending, in-progress, and completed tasks from the active Master Tracker with clickable links, track separation, and progress percentage.
---

# /list-tasks - Improvement Tasks Inspector

When the user types `/list-tasks`, "list task", or asks to "lihat task" / "tampilkan task", this skill reads the active Master Tracker and presents a clear status report of all pending and completed tasks.

---

## Execution Protocol

### Step 1: Discover Active Tracker
1. Scan `docs/improvements/` for the latest dated folder (e.g. `docs/improvements/YYYY-MM-DD_improvements/`).
2. Locate the active Master Tracker file(s) (`tasks/00-master-tracker-*.md`).
3. If multiple trackers exist in the active directory, identify the uncompleted ones.

### Step 2: Extract & Format Tasks
Read the task markdown files in `tasks/` and sort them per track using **Natural Numeric Sort** (`A01` < `A02` < ... < `A09` < `A10` < `A11`; `B01` < `B02` < ...; `C01` < `C02` < ...) to extract:
- **Task ID** (e.g., `A04`, `A05`, `B03`, `C02`) - dipastikan unik per hari
- **Task Name & Link** (`[Nama Task](file:///path/to/task.md)`)
- **Track** (`Track A (Frontend)` / `Track B (Backend)` / `Track C (Verification)`)
- **Status** (`🟡 PENDING`, `🔵 IN PROGRESS`, `🟢 COMPLETED`)
- **Assignee** (`Frontend Architect`, `Backend Engineer`, `Lead Verifier`)

### Step 3: Present Markdown Report
Display a structured table to the user:

```markdown
### 📋 Status Task Improvement Aktif

**Folder**: `docs/improvements/YYYY-MM-DD_improvements/`  
**Tracker**: `[00-master-tracker-*.md](...)`  
**Progress**: X / Y task selesai (Z%)

| Track | ID | Nama Task | Assignee | Status |
|---|---|---|---|---|
| Track A | A01 | [Nama Task A](...) | Frontend Architect | 🟡 PENDING |
| Track B | B01 | [Nama Task B](...) | Backend Engineer | 🟡 PENDING |
| Track C | C01 | [Pengujian & Verifikasi](...) | Lead Verifier | 🟡 PENDING |
```

### Step 4: Suggest Action Commands
Remind the user of the available execution commands:
- Ketik `/do` untuk mengeksekusi task pending berikutnya secara bertahap satu per satu (misal pasangan Track A + Track B secara paralel).
- Ketik `/do <topic>` untuk menargetkan topik Master Tracker tertentu.
- Ketik `/do <ID>` (contoh: `/do A04` atau `/do B03`) untuk mengeksekusi task tertentu.
