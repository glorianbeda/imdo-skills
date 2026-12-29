---
name: improvements
description: Automated Dual-Track Improvements Workflow. Reads decided `/discuss` options and raw notes, generates PRD, Master Tracker (Main Task), and isolated dual-track subtasks (Track A for Frontend, Track B for Backend, Track C for Verification), and syncs `.imdo/` state for the Herdr Harness.
---

# /improvements - Automated Dual-Track Improvements Workflow

When the user types `/improvements`, `/improvements [topic]`, or `/improvements [discussion-id]` (e.g., `/improvements D01`), this skill autonomously generates complete planning documentation, PRD, Master Tracker (Main Task), and decoupled Sub-Tasks divided into **Track A (Frontend)**, **Track B (Backend)**, and **Track C (Verification)** for parallel multi-agent execution.

---

## Execution Protocol

Follow these steps strictly:

### Step 1: Identify Topic, Read Discussion Decisions & Notes
1. Jika argumen berbentuk Discussion ID (misal `D01`) atau Note ID (`N01`), baca `.imdo/discussions.json` dan `.imdo/notes.json`.
   - **WAJIB**: Baca setiap pertanyaan yang memiliki `selected` option (dan `custom_note`) di `.imdo/discussions.json` — semua spesifikasi PRD & task **HARUS mengikuti pilihan user tersebut**.
   - Jika masih ada pertanyaan dengan `selected: null`, peringatkan user secara singkat dan tanyakan apakah ingin memilih opsi dulu (atau pakai opsi `(Recommended)`).
2. Jika user memberi topik bebas tanpa discussion ID, periksa apakah ada discussion aktif yang cocok; jika tidak ada, gunakan topik langsung.

### Step 2: Create Date-Based Improvement Directory & Scan Existing Sequence
1. Target Directory: `docs/improvements/YYYY-MM-DD_improvements/` (using today's date).
2. Sub-directory: `docs/improvements/YYYY-MM-DD_improvements/tasks/`.
3. **Day-Wide Unique Sequence Scanner (ATURAN WAJIB)**:
   - **PRD Index**: Pindai `[0-9][0-9]-*-prd.md` → lanjutkan dari `max_prd + 1`.
   - **Track A Task ID**: Pindai `tasks/A[0-9]*-*.md` → lanjutkan dari `max_A + 1` (`A01`, `A02`, ..., `A10`).
   - **Track B Task ID**: Pindai `tasks/B[0-9]*-*.md` → lanjutkan dari `max_B + 1` (`B01`, `B02`, ..., `B10`).
   - **Track C Task ID**: Pindai `tasks/C[0-9]*-*.md` → lanjutkan dari `max_C + 1` (`C01`, `C02`, ...).
   - **Zero Duplicate IDs Per Day**: Dilarang mereset penomoran kembali ke `01` pada hari yang sama.

### Step 3: Create PRD (`0<n>-<topic-slug>-prd.md`)
Structure:
1. `# PRD: <Judul Fitur / Peningkatan>`
2. `## 0. Keputusan Terkunci dari /discuss` (tabel `Q1/Q2/...` → opsi terpilih + catatan user, jika berasal dari discussion)
3. `## 1. Background & Problem Statement`
4. `## 2. Tujuan & Sasaran (Objectives)`
5. `## 3. Analisis Audit File yang Perlu Dimodifikasi / Dibuat`
6. `## 4. Arsitektur & Spesifikasi Fitur / Teknis`
7. `## 5. Validasi & Kriteria Keberhasilan (Acceptance Criteria)`

### Step 4: Create Master Tracker (`tasks/00-master-tracker-<topic-slug>.md`)
Selalu sertakan `<topic-slug>` agar tidak menimpa topik lain di hari yang sama.
- **Metadata**: Document ID, Parent PRD, Source Discussion (`Dxx`), Source Note (`Nxx`), Target Repository, Date, Status (`🟡 IN PLANNING / READY FOR EXECUTION`).
- `## 1. Ringkasan Eksekutif & Objektif`
- `## 2. Diagram Alur Sistem (System Flowcharts)`: Mermaid diagram.
- `## 3. Kontrak Antarmuka (Decoupled API & Component Props Contract)`: JSON schema + props contract.
- `## 4. Master Task Checklist / Dual-Track Tracker Table`: Track A (Frontend), Track B (Backend), Track C (Verification).

### Step 5: Automatically Generate All Sub-Task Files in `tasks/`
1. **Track A — Frontend Specialist (`A<seq>-task-<name>.md`)**:
   - Strict File Boundary: direktori frontend saja.
   - Anti-AI-Slop & `ui-ux-pro-max` guidelines, zero emojis as UI icons, zero native browser dialogs.
2. **Track B — Backend Specialist (`B<seq>-task-<name>.md`)**:
   - Strict File Boundary: direktori backend/routes/database/tests saja.
   - Slim Controller, Validation Layer, Domain Service, contextual logging.
   - **Test Hygiene & Zero-Proliferation (`Append-First`, 1 Domain = 1 File Test, no UI-cosmetic tests)**.
3. **Track C — Final Verification (`C<seq>-task-<name>.md`)**:
   - Format `C%02d-task-<name>.md` (dilarang `XX-`).
   - E2E testing, linter/formatter/build check, zero-regression verification.
   - **Post-Test Data Cleanup & Zero Collateral Damage**: hapus hanya ID/path data uji spesifik; dilarang `truncate`/bulk delete.

### Step 6: Sync `.imdo/` State for Herdr Harness
1. Jika berasal dari discussion (`Dxx`), ubah `status` menjadi `planned` di `.imdo/discussions.json`.
2. Jika terkait note (`Nxx`), ubah `status` menjadi `planned` dan isi `topic_slug` di `.imdo/notes.json`.
3. Perbarui `.imdo/state.json` (jika ada) agar node `planner` berstatus `completed`, `track_a` / `track_b` siap `pending`, dan daftar worker dapat langsung mengambil task otomatis.

### Step 7: Post-Creation Report
1. Output clickable links to PRD & Master Tracker.
2. Inform user they can run:
   - `/do` (parallel Track A + B execution)
   - `/do <task-id>` (single task)
   - `/list-tasks` (inspect queue & worker assignments)
   - Or assign tasks directly to named workers from the **IMDO Herdr Harness** dashboard / Kanban board.
3. Wait for confirmation before starting code execution.
