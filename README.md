# 🚀 Antigravity Workflow Skills & UI/UX Pro Max

Koleksi **Agent Skills** siap pakai untuk **Google Antigravity** (dan AI coding agent yang mendukung standar `SKILL.md` di `.agent/skills/` atau `.agents/skills/`).

Repository ini berisi **Dual-Track Improvements Workflow** lengkap (`/discuss` → `/improvements` → `/list-tasks` → `/do`) beserta **`ui-ux-pro-max`** (design system intelligence, 79+ UI styles, 192 palet warna, 74 font pairings, dan 119 UX guidelines) sehingga rekan tim bisa langsung menginstall dan memakai workflow yang sama di laptop masing-masing hanya dengan **1 perintah**.

---

## ✨ Daftar Skills yang Tersedia

| Skill | Perintah / Trigger | Fungsi Utama |
| :--- | :--- | :--- |
| **Notes Inbox** | `/notes`, `/notes add <catatan>` | Menyimpan catatan mentah perbaikan ke `.imdo/notes.json` dengan status triase (`raw` → `discussing` → `decided` → `planned` → `done`). |
| **System Analyst** | `/discuss <Nxx|topik>` | Analisis arsitektur + **pertanyaan opsi jawaban (`A/B/C` + `Recommended`)** tersimpan di `.imdo/discussions.json` agar bisa dipilih via CLI maupun **Herdr Harness**. |
| **Dual-Track Planner** | `/improvements <Dxx|topik>` | Membaca opsi terpilih dari `/discuss`, lalu menghasilkan PRD, Master Tracker, dan Sub-Tasks **Track A (FE)**, **Track B (BE)**, & **Track C (Verify)** dengan ID unik per hari. |
| **Task Inspector** | `/list-tasks` | Menampilkan notes, diskusi menunggu pilihan, worker roster, dan progres task aktif (`🟡 PENDING`, `🔵 IN PROGRESS`, `🟢 COMPLETED`). |
| **Parallel Executor** | `/do`, `/do <topik>`, `/do <ID>` | Mengeksekusi Track A & Track B **secara paralel** dengan file locking & sinkronisasi status worker ke `.imdo/state.json`. |
| **Deployer Agent** | `/deployer` | Agen khusus rilis: pre-flight check, pilih mode rilis, sinkronisasi versi ke `.imdo/state.json`, dan lindungi raw notes aktif. |
| **Release Manager** | `/release` | Membersihkan `docs/improvements/` (catatan aktif aman!), merangkum perubahan sesuai tanggal ke `CHANGELOG.md`, dan memastikan ter-track di git. |
| **Release Publisher** | `/release-publish`, `/release-publish-mayor` | Menjalankan `/release` lalu bump versi (`v2.x` → `v2.(x+1)` atau `v3.0`), commit, tag, dan push. |
| **UI/UX Pro Max** | Otomatis saat desain UI | Database lokal & generator design system (`search.py`, `design_system.py`) untuk mencegah tampilan generik / AI-slop. |

---

## 🔄 Alur Kerja (Workflow Overview)

```mermaid
flowchart LR
    N["📝 /notes<br/>Raw Notes Inbox"] --> B["/discuss &lt;Nxx&gt;<br/>Lead System Analyst"]
    B --> O["🎛️ Pilih Opsi A/B/C<br/>(CLI / Herdr Harness)"]
    O --> C["/improvements &lt;Dxx&gt;<br/>PRD + Master Tracker + Tasks"]
    C --> D["/list-tasks<br/>Kanban &amp; Worker Queue"]
    D --> E["/do<br/>Parallel Workers"]
    E --> F["Track A: Frontend"]
    E --> G["Track B: Backend"]
    F --> H["Track C: Verifier"]
    G --> H
    H --> I["🟢 ALL TASKS COMPLETED"]
    I --> J["🚀 /deployer · /release-publish<br/>Bump Version + CHANGELOG + Tag"]
```

---

## ⚡ Cara Install Cepat (Untuk Laptop Teman / Rekan Tim)

Buka terminal di dalam **folder proyek** Anda (atau di mana saja jika ingin install secara global), lalu jalankan salah satu perintah berikut:

### 🐧 macOS / Linux / Git Bash (Windows)

**1. Install ke proyek yang sedang dibuka (Direkomendasikan):**
```bash
curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash
```

**2. Install ke proyek + sertakan template `AGENTS.md`:**
```bash
curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash -s -- --with-agents-md
```

**3. Install secara Global (aktif di semua proyek di laptop Anda):**
```bash
curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash -s -- --global
```

---

### 🪟 Windows PowerShell

**1. Install ke proyek yang sedang dibuka:**
```powershell
irm https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.ps1 | iex
```

**2. Install secara Global atau dengan `AGENTS.md` (via clone):**
```powershell
git clone https://github.com/glorianbeda/imdo-skills.git $env:TEMP\ag-skills
& $env:TEMP\ag-skills\install.ps1 -WithAgentsMd
# Atau untuk global:
& $env:TEMP\ag-skills\install.ps1 -Global
```

---

### 🛠️ Install Manual (Via Git Clone)

Jika ingin melihat isi repo atau menginstall ke folder proyek tertentu:

```bash
git clone https://github.com/glorianbeda/imdo-skills.git
cd imdo-skills

# Install ke folder proyek target
./install.sh --project /path/to/proyek-kamu --with-agents-md
```

---

## 🔄 Cara Update Skills yang Sudah Terpasang

Jika ada pembaruan skill baru di repository ini, Anda **cukup menjalankan ulang perintah installer** yang sama (tidak perlu menghapus folder `.agent/skills/` secara manual):

- **Otomatis Update**: `install.sh` dan `install.ps1` akan mendeteksi skill yang sudah ada lalu **otomatis memperbaruinya** (`↻ Memperbarui skill: ...`) serta menambahkan skill baru yang belum terpasang.
- **Aman untuk `AGENTS.md`**: Jika Anda menambahkan flag `--with-agents-md` / `-WithAgentsMd`, file `AGENTS.md` yang sudah ada di proyek Anda **tidak akan ditimpa** (otomatis dilewati).

**Update di Proyek Aktif (macOS / Linux / Git Bash):**
```bash
curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash
```

**Update Global (macOS / Linux / Git Bash):**
```bash
curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash -s -- --global
```

**Update di Windows PowerShell:**
```powershell
irm https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.ps1 | iex
```

---

## 📂 Struktur Repository

```text
imdo-skills/
├── README.md                  # Dokumentasi utama & panduan instalasi
├── WORKFLOW.md                # Panduan detail penggunaan Dual-Track Workflow
├── LICENSE                    # Lisensi MIT
├── install.sh                 # Installer otomatis macOS / Linux / Git Bash
├── install.ps1                # Installer otomatis Windows PowerShell
├── templates/
│   └── AGENTS.md              # Template aturan proyek agar agent konsisten
└── skills/
    ├── discuss/
    │   └── SKILL.md           # Skill /discuss (Lead System Analyst)
    ├── improvements/
    │   └── SKILL.md           # Skill /improvements (PRD & Task Generator)
    ├── list-tasks/
    │   └── SKILL.md           # Skill /list-tasks (Task Progress Inspector)
    ├── do/
    │   └── SKILL.md           # Skill /do (Parallel Dual-Agent Executor)
    ├── release/
    │   └── SKILL.md           # Skill /release (Changelog & Docs Cleanup)
    ├── release-publish/
    │   └── SKILL.md           # Skill /release-publish (Minor Version Bump v2.x)
    ├── release-publish-mayor/
    │   └── SKILL.md           # Skill /release-publish-mayor (Major Version Bump v3.0)
    └── ui-ux-pro-max/         # Skill UI/UX Pro Max (Design Intelligence)
        ├── SKILL.md
        ├── data/
        ├── references/
        └── scripts/
```

---

## 📖 Cara Menggunakan Sehari-hari

1. **Mulai dengan Diskusi Teknis:**
   ```text
   /discuss fitur export laporan transaksi ke PDF dan Excel
   ```
   Agent akan berperan sebagai *Lead System Analyst* dan membedah kebutuhan, diagram alur, dampak database, serta edge cases.

2. **Generate PRD & Tasks Dual-Track:**
   ```text
   /improvements export laporan transaksi
   ```
   Agent otomatis membuat folder `docs/improvements/YYYY-MM-DD_improvements/` berisi PRD, Master Tracker, dan file tugas terpisah (`A01`, `B01`, `C01`, dst.).

3. **Pantau Daftar Tugas:**
   ```text
   /list-tasks
   ```

4. **Eksekusi Paralel Step-by-Step:**
   ```text
   /do
   ```
   Agent menjalankan pasangan `A01` (Frontend) + `B01` (Backend) secara bersamaan, lalu berhenti agar Anda bisa review. Ketik `/do` lagi untuk pasangan berikutnya hingga `Track C` selesai.
   - Bisa juga target topik tertentu: `/do laporan`
   - Bisa juga target 1 task spesifik: `/do A02` atau `/do B01`

5. **Rilis & Changelog Otomatis:**
   ```text
   /release                  # Hapus docs/ -> CHANGELOG.md sesuai tanggal (belum tag versi)
   /release-publish          # Hapus docs/ -> CHANGELOG.md + bump versi minor (v2.x -> v2.(x+1))
   /release-publish-mayor    # Hapus docs/ -> CHANGELOG.md + bump versi parent/major (v2.x -> v3.0)
   ```

6. **Gunakan `ui-ux-pro-max` untuk Riset Desain (Opsional, membutuhkan Python 3):**
   ```bash
   python3 .agent/skills/ui-ux-pro-max/scripts/search.py "analytics dashboard clean" --design-system
   ```

> Untuk penjelasan mendalam mengenai aturan locking, penomoran unik per hari, dan isolasi file, baca [WORKFLOW.md](./WORKFLOW.md).

---

## 📋 Prasyarat

- **Git** (untuk instalasi via one-liner atau clone)
- **Python 3** (opsional, dibutuhkan jika menjalankan script pencarian `ui-ux-pro-max`)
- **Google Antigravity** atau AI coding tool yang membaca folder `.agent/skills/` / `.agents/skills/`

---

## 📄 Lisensi

Proyek ini dirilis di bawah lisensi [MIT](./LICENSE). Silakan gunakan, modifikasi, dan bagikan ke tim Anda.
