---
name: improvements
description: Automated Dual-Track Improvements Workflow. Generates PRD, Master Tracker (Main Task), and isolated dual-track subtasks (Track A for Frontend, Track B for Backend, Track C for Verification) for concurrent dual-agent execution, enforcing anti-AI-slop standards and clean code architecture.
---

# /improvements - Automated Dual-Track Improvements Workflow

When the user types `/improvements`, runs `/improvements [target/topic]`, or asks to "buat improvements" / "bikin improvements", this skill autonomously generates complete planning documentation, PRD, Master Tracker (Main Task), and decoupled Sub-Tasks divided into **Track A (Frontend)**, **Track B (Backend)**, and **Track C (Verification)** for parallel multi-agent execution.

---

## Execution Protocol

Follow these steps strictly:

### Step 1: Identify Topic & Module Target
1. If the user provided a topic/target (e.g., `/improvements auth flow` or `/improvements dashboard analytics`), use it.
2. If no topic was provided, ask the user or pick the highest-priority architectural/feature target discussed in the current session.

### Step 2: Create Date-Based Improvement Directory & Scan Existing Sequence
1. Target Directory: `docs/improvements/YYYY-MM-DD_improvements/` (using today's date).
2. Sub-directory: `docs/improvements/YYYY-MM-DD_improvements/tasks/`.
3. **Pemeriksaan File Eksisting & Day-Wide Unique Sequence Scanner (ATURAN WAJIB)**:
   Sebelum membuat PRD, Master Tracker, atau Sub-Tasks baru, periksa apakah folder hari ini sudah ada file sebelumnya:
   - **PRD Index**: Pindai `docs/improvements/YYYY-MM-DD_improvements/[0-9][0-9]-*-prd.md`. Tentukan index tertinggi `max_prd`. File PRD baru diberi nama `0<max_prd + 1>-<topic-slug>-prd.md` (misal jika sudah ada `01-..` dan `02-..`, maka PRD berikutnya adalah `03-<topic-slug>-prd.md`).
   - **Track A Task ID**: Pindai `tasks/A[0-9]*-*.md`. Ekstrak nomor integer tertinggi `max_A`. Task Track A baru **WAJIB MELANJUTKAN** dari `max_A + 1` (format 2-digit: `A01`, `A02`, ..., `A10`, `A11`).
   - **Track B Task ID**: Pindai `tasks/B[0-9]*-*.md`. Ekstrak nomor integer tertinggi `max_B`. Task Track B baru **WAJIB MELANJUTKAN** dari `max_B + 1` (format 2-digit: `B01`, `B02`, ..., `B10`, `B11`).
   - **Track C Task ID**: Pindai `tasks/C[0-9]*-*.md`. Ekstrak nomor integer tertinggi `max_C`. Task Track C baru **WAJIB MELANJUTKAN** dari `max_C + 1` (format 2-digit: `C01`, `C02`, ...).
   - **ATURAN MUTLAK KEUNIKAN ID DALAM SEHARI (ZERO DUPLICATE TASK IDS PER DAY)**:
     - DILARANG KERAS mereset penomoran kembali ke `A01`, `B01`, atau `C01` jika di hari tersebut sudah ada task Track A, B, atau C sebelumnya!
     - Setiap Task ID (`Axx`, `Bxx`, `Cxx`) WAJIB UNIK secara global per hari (*day-wide globally unique identifier*).
     - Contoh: Jika hari ini sudah ada `A01` sampai `A04`, maka improvement berikutnya di hari yang sama WAJIB dimulai dari `A05`, tidak boleh ada file `A01` kedua. Hal ini menjamin saat pengguna mengeksekusi `/do A01`, sistem 100% fokus mengeksekusi task `A01` yang tepat tanpa salah sasaran (*no ambiguity between xxx and xxy*).

### Step 3: Create PRD (`0<n>-<topic-slug>-prd.md`)
Structure:
1. `# PRD: <Judul Fitur / Peningkatan>`
2. `## 1. Background & Problem Statement`: Root-cause analysis, pain points, file line count / complexity audit.
3. `## 2. Tujuan & Sasaran (Objectives)`: Concrete target metrics (e.g., modularize monolithic components, split fat controller into Slim Controller + Validation + Services).
4. `## 3. Analisis Audit File yang Perlu Dimodifikasi / Dibuat`: Full list of affected files across Frontend, Backend, Routes, Migrations, and Tests.
5. `## 4. Arsitektur & Spesifikasi Fitur / Teknis`: Technical specifications, UI/UX interaction, domain logic.
6. `## 5. Validasi & Kriteria Keberhasilan (Acceptance Criteria)`: Explicit automated tests, linter/formatter checks, zero-regression criteria.

### Step 4: Create Master Tracker (Main Task) (`tasks/00-master-tracker-<topic-slug>.md`)
Selalu sertakan `<topic-slug>` pada nama Master Tracker (contoh: `tasks/00-master-tracker-traffic-analytics.md`) agar tidak saling menimpa jika terdapat beberapa perbaikan dalam satu hari.

Structure:
- **Metadata**: Document ID, Parent PRD, Target Repository, Date, Status (`🟡 IN PLANNING / READY FOR EXECUTION`).
- `## 1. Ringkasan Eksekutif & Objektif`
- `## 2. Diagram Alur Sistem (System Flowcharts)`: Mermaid diagram.
- `## 3. Kontrak Antarmuka (Decoupled API & Component Props Contract)`:
  - Exact JSON request/response schema.
  - Component props / state contract.
  - *This contract guarantees Frontend and Backend can work in parallel without merge conflicts!*
- `## 4. Master Task Checklist / Dual-Track Tracker Table`:
  - **Track A (Frontend)**: UI, components, state management, responsive styling, accessibility.
  - **Track B (Backend)**: Slim Controllers/Handlers, Validation Requests, Domain Services, Models/Queries, Unit/Feature Tests.
  - **Track C (Integration)**: Final verification, E2E checks, linter/formatter checks.

### Step 5: Automatically Generate All Sub-Task Files in `tasks/`
Directly generate all task markdown files dengan ID sekuensial unik lanjutan yang telah dihitung pada Step 2:

1. **Track A — Frontend Specialist (`A<seq>-task-<name>.md`, contoh: `A01-...` atau lanjutan `A05-...`)**:
   - Header: `Task ID` (unik per hari), `Track: Track A (Frontend)`, `Assignee: Frontend Architect`.
   - **Strict File Boundary**: HANYA boleh menyentuh direktori Frontend proyek (misal `resources/views/**`, `resources/js/**`, `resources/css/**`, `src/components/**`, `src/pages/**`, dll.).
   - **Anti-AI-Slop & UI Standards**:
     - Check `ui-ux-pro-max` guidelines via `python3 .agent/skills/ui-ux-pro-max/scripts/search.py` (sesuaikan path `.agent` / `.agents` jika berbeda).
     - Zero emojis as UI icons (gunakan SVG icon library proyek seperti Lucide/Heroicons).
     - Zero native browser dialogs (`confirm`, `alert`, `prompt`) jika proyek memiliki komponen modal/toast kustom.
     - Modularize large views/components into small, reusable components.

2. **Track B — Backend Specialist (`B<seq>-task-<name>.md`, contoh: `B01-...` atau lanjutan `B03-...`)**:
   - Header: `Task ID` (unik per hari), `Track: Track B (Backend)`, `Assignee: Backend Engineer`.
   - **Strict File Boundary**: HANYA boleh menyentuh direktori Backend proyek (misal `app/**`, `routes/**`, `database/**`, `src/server/**`, `tests/**`, dll.).
   - **Clean Architecture Standards**:
     - Slim Controller / Handler pattern (HTTP orchestration only).
     - Dedicated Validation layer (`FormRequest`, Zod/Joi schema, etc.).
     - Domain Service layer for business logic.
     - Never swallow exceptions; use contextual logging.
     - **Test Hygiene & Zero-Proliferation Policy (Multi-Stack)**:
       - **1 Domain/Modul = 1 File Test (`Append-First`)**: Sebelum membuat file test baru, pindai direktori test proyek (`tests/`, `__tests__/`, `spec/`, dll.). Jika file test untuk domain/modul tersebut sudah ada (misal `AuthTest.php`, `auth.test.ts`, `test_payment.py`, `order_test.go`), **WAJIB tambahkan test case baru ke dalam file tersebut** (`append`), **DILARANG** membuat file test baru per task/bugfix.
       - **Fokus pada Logic & Contract**: Tulis automated test hanya untuk business logic, auth/permissions, payment/idempotency, API contract, atau schema/migration.
       - **Dilarang Membuat Test untuk Kosmetik UI**: Perubahan tampilan/CSS/layout/markup statis murni tidak perlu dibuatkan unit/feature test; cukup verifikasi lewat build/typecheck/lint.

3. **Track C — Final Verification (`C<seq>-task-<name>.md`, contoh: `C01-...` atau lanjutan `C02-...`)**:
   - STANDAR PENAMAAN: Gunakan format `C%02d-task-<name>.md` (contoh: `C01-task-verification.md`, `C02-...`). DILARANG menggunakan prefix ambigu `XX-` agar dapat ditarget secara spesifik via `/do C01`.
   - E2E testing of the integrated feature.
   - Code formatting & linting checks (e.g., `vendor/bin/pint`, `eslint`, `prettier`, `npm run build`).
   - Zero-regression test verification.
   - **Post-Test Data Cleanup & Zero Collateral Damage Protocol**:
     - Setiap data uji coba / dummy (user uji, transaksi test, berkas storage sementara, token uji) yang dibuat saat testing **WAJIB DIHAPUS SEGERA** setelah pengujian selesai.
     - **Proteksi Mutlak Data Lain (Zero Collateral Damage)**: HANYA hapus data testing dengan target ID spesifik yang dibuat saat pengujian (`whereIn('id', $testIds)`). Dilarang keras melakukan `truncate`, bulk delete tanpa filter ketat, atau menghapus data riil/eksisting.

### Step 5.1: Mandatory Post-Test Data Cleanup & Safety Protocol
Ketika merancang dan mendokumentasikan skenario testing di dalam sub-task (khususnya Track B dan Track C):
1. **Pemberian Identitas Data Uji yang Jelas**: Setiap data uji yang dibuat secara manual atau via script wajib menggunakan identifier atau prefix yang mudah dilacak (misal: `test_dev_*`, unique UUID, atau dicatat ID record-nya).
2. **Pembersihan Otomatis Pasca-Test (Tear-down)**: Setelah verifikasi perilaku sistem berhasil, eksekusi query/script penghapusan khusus untuk record/file uji coba tersebut.
3. **Larangan Keras Penghapusan Massal / Data Lain**:
   - Dilarang keras menggunakan perintah destruktif seperti `truncate`, `DELETE FROM <table>` tanpa klausa `WHERE` eksplisit, atau `Model::query()->delete()`.
   - Data di luar testing wajib dijamin 100% aman dan utuh.

### Step 6: Post-Creation Report & Commands Integration
1. Output clickable links to the PRD and Master Tracker.
2. Inform the user that tasks are ready to be executed concurrently via parallel dual-agent:
   - User can type `/do` to immediately execute pending tasks step-by-step in parallel.
   - User can type `/do <task-id>` to execute a specific task.
   - User can type `/list-tasks` to inspect all tasks and progress status.
3. Wait for user confirmation (or `/do` command) before starting code execution.
