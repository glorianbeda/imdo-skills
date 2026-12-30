---
name: do
description: Execute pending improvement tasks step-by-step. Use `/do` to run the next pending task(s) topic-by-topic (executing Track A and Track B concurrently within the active topic until its Track C verification is complete), `/do <topic>` to target a specific topic, or `/do <task-id>` (e.g., `/do A04` or `/do B03`) to execute a specific task with strict single-task targeting.
---

# /do - Step-by-Step Task Execution Engine (Parallel Dual-Agent with Topic-First Tracker Boundary)

When the user types `/do`, `/do [topic]`, or `/do [task-id]`, this skill executes improvement tasks **secara bertahap satu per satu (step-by-step)** dengan pembatasan topik yang ketat (**Topic-First / Tracker-Bound Execution**):

- **Tanpa Argumen (`/do`)**:
  - Secara otomatis memilih **Master Tracker topik pertama yang belum selesai** (`tasks/00-master-tracker-*.md`).
  - Mengambil **1 task pending dari Track A dan 1 task pending dari Track B HANYA DARI TOPIK TERSEBUT** untuk dieksekusi bersamaan (Dual-Agent Parallel Execution).
  - **DILARANG MENCAMPUR ADUK TOPIK**: Sistem TIDAK AKAN PERNAH mengambil Track A dari topik 1 dan Track B dari topik 2.
  - Setelah Track A & Track B topik tersebut selesai, sistem langsung mengeksekusi **Track C (Verifikasi) dari topik tersebut**.
  - Hanya ketika topik tersebut 100% tuntas (`🟢 ALL TASKS COMPLETED`), pemanggilan `/do` berikutnya akan melangkah ke topik berikutnya!
- **Target Topik (`/do <topic>`)**:
  - Memfokuskan eksekusi pada topik tertentu (contoh: `/do hero`, `/do footer`, atau nomor PRD `/do 02`).
- **Task Spesifik (`/do <task-id>`)**:
  - Mengeksekusi task tertentu (contoh: `/do A01`, `/do B03`, `/do C02`) dengan **resolusi target eksak (strict exact match)** sehingga agen 100% fokus pada task yang diminta tanpa risiko ambigu atau salah sasaran (`xxx` vs `xxy`).
- **Multi-Terminal Concurrency Guard**:
  - Menerapkan **Immediate Atomic Claim & File Locking (`tasks/.locks/`)**. Sesi lain otomatis melewati (*auto-skip*) task yang sedang `🔵 IN PROGRESS` dan mengambil task pending berikutnya yang bebas.
- Setelah satu pasangan/langkah selesai, agen memperbarui status menjadi `🟢 COMPLETED`, melepaskan lock file, melaporkan hasil perubahan secara ringkas, dan **berhenti (stop)** agar pengguna dapat me-review sebelum melanjutkan ke task berikutnya dengan mengetik `/do` kembali.

---

## Execution Protocol

### Step 1: Detect Active Improvement Directories, Locks, Claims, & Target Tasks
1. Scan **SEMUA** folder `docs/improvements/*_improvements/` (urutkan kronologis) — **jangan hanya folder tanggal terbaru**! Task `PENDING`, `IN PROGRESS`, `BLOCKED`, `INTERRUPTED`, atau lock dari tanggal sebelumnya yang belum selesai **WAJIB tetap dianggap aktif** dan tidak boleh diabaikan.
2. Pastikan direktori lock tersedia pada folder terkait: `docs/improvements/<folder>/tasks/.locks/`.
3. Pindai file lock aktif di `tasks/.locks/*.lock` serta `.imdo/claims.json`:
   - Task yang memiliki file `.lock` aktif (< 30 menit) atau berstatus `🔵 IN PROGRESS` di Master Tracker dianggap **SEDANG BERJALAN di sesi/terminal lain** dan **WAJIB DILEWATI (SKIPPED)**.
   - Jika lock file berusia > 30 menit (**stale** akibat koneksi terputus / crash) atau ada claim `status: "active" | "interrupted" | "stale"` yang belum `released`:
     - **JANGAN menganggap task selesai dan JANGAN menghapusnya diam-diam**.
     - Tandai status task sebagai `⚠️ INTERRUPTED` (jika belum `⛔ BLOCKED`), catat pemulihan di `.imdo/state.json` `events`, inspeksi `git status` / `git diff` terlebih dahulu, lalu ambil alih/lanjutkan hingga verifikasi benar-benar lulus.
   - Jika sebuah task punya status beda antara file task dan Master Tracker (mis. file `PENDING`/`BLOCKED`, tracker `COMPLETED`), **anggap BELUM SELESAI** sampai diverifikasi ulang.

4. Tentukan target task yang akan dieksekusi:

   - **Kasus A: `/do` (Tanpa Argumen - Topic-First / Tracker-Bound Execution)**:
     1. **Pilih Active Master Tracker (Boundary Topik)**:
        - Pindai semua Master Tracker di folder hari ini: `tasks/00-master-tracker-*.md`.
        - Urutkan berdasarkan urutan pembuatan / nomor PRD.
        - Temukan **Master Tracker PERTAMA yang belum selesai** (status belum `🟢 ALL TASKS COMPLETED` dan masih memiliki task pending/unlocked).
        - Jika semua Master Tracker sudah berstatus `🟢 ALL TASKS COMPLETED`, laporkan: *"🎉 Seluruh topik perbaikan hari ini telah selesai 100%!"*
     2. **Isolasi Task pada Topik Tersebut Saja (Strict Topic Boundary)**:
        - Baca tabel checklist pada Master Tracker terpilih tersebut. Dapatkan daftar Task ID yang menjadi milik topik ini saja.
        - Urutkan task dalam topik tersebut dengan **Natural Numeric Sort** (`A01` < `A02` < ...; `B01` < ...; `C01` < ...).
        - Ambil **1 task Track A pending & unlocked terendah DARI TOPIK INI**.
        - Ambil **1 task Track B pending & unlocked terendah DARI TOPIK INI**.
        - **Larangan Kontaminasi Lintas Topik**: Jika di topik ini Track B sudah habis tetapi Track A masih ada sisa (atau sebaliknya), jalankan sisa task tersebut HANYA dari topik ini. Dilarang keras mengambil task dari topik/tracker lain!
        - Jika seluruh task Track A dan Track B di topik ini sudah selesai, ambil **1 task Track C (Verifikasi & Testing) DARI TOPIK INI** (misal: `C01`, `C02`, ...).
        - Begitu Track C selesai, perbarui status Master Tracker topik ini menjadi `🟢 ALL TASKS COMPLETED`.

   - **Kasus B: `/do <topic>` (Target Topik Tertentu)**:
     - Jika argumen yang dimasukkan bukan berformat Task ID (bukan regex `^[ABC][0-9]+$`), sistem mencocokkannya sebagai kata kunci topik (misal: `/do hero`, `/do footer`, `/do auth`, atau `/do 02`).
     - Cari file Master Tracker yang cocok dengan keyword: `tasks/00-master-tracker-*<keyword>*.md`.
     - Terapkan alur Kasus A di atas secara eksklusif pada Master Tracker topik yang dipilih tersebut.

   - **Kasus C: `/do <task-id>` (Task Spesifik - Strict Exact Resolution)**:
     1. **Normalisasi Task ID**:
        - Trim spasi dan ubah ke uppercase: misal `a04` -> `A04`, `b03` -> `B03`.
        - Jika user memasukkan format 1 digit angka (misal `A1` atau `b3`), normalisasi ke format 2-digit (`A01`, `B03`).
     2. **Pencarian File Eksak (Exact-Prefix Anchored Matching)**:
        - Cari file di `tasks/` dengan prefix eksak: `tasks/${TARGET_ID}-*.md` (contoh: jika target `A01`, cari pola `tasks/A01-*.md`).
        - **DILARANG MENGGUNAKAN WILDCARD LONGGAR**: Jangan pernah mencari `*${TARGET_ID}*` atau regex tanpa batas awal! Mencari `*A01*` akan menyebabkan kerancuan karena dapat mencocokkan `A010`, `A011`, atau `A012`.
        - **Fokus Tunggal & Pencegahan Kerancuan (xxx vs xxy)**: Pastikan agen HANYA mengeksekusi file yang memiliki prefix ID persis `${TARGET_ID}-`. Dilarang melompat atau berpindah ke file task lain.
     3. **Validasi Jumlah File yang Ditemukan**:
        - **0 file ditemukan**:
          - **Cek dulu baris `${TARGET_ID}` di seluruh `tasks/00-master-tracker-*.md`** sebelum langsung berhenti!
          - Jika berstatus `⚪ REMOVED` / `MERGED` / `SUPERSEDED` / `DUPLICATE` / `DELETED`: laporkan bahwa task tersebut **sudah ditutup/dihapus** (tidak perlu dieksekusi) dan sarankan task berikutnya. **BERHENTI (STOP)**.
          - Jika masih tercatat `PENDING` / `BLOCKED` / `IN PROGRESS` di Master Tracker (file task hilang atau sudah digantikan task lain seperti `A50`): laporkan temuan pengganti/duplikatnya dan **tawarkan sinkronisasi baris Master Tracker menjadi `🟢 COMPLETED` (digantikan `<ID>`) atau `⚪ REMOVED`** (jika Master Tracker tidak sedang dikunci claim worker lain). **BERHENTI (STOP)**.
          - Jika benar-benar tidak ada di file maupun Master Tracker: laporkan error: *"❌ Task ${TARGET_ID} tidak ditemukan di folder aktif docs/improvements/.../tasks/."* Tampilkan daftar Task ID yang tersedia, lalu **BERHENTI (STOP)**.
        - **> 1 file ditemukan (Duplikasi Legasi)**: Laporkan daftar file yang berkonflik dan minta user menyebutkan nama file lengkap agar tidak salah eksekusi. **BERHENTI (STOP)**.
        - **Tepat 1 file ditemukan**: Target terverifikasi valid (`targetTaskFile`).
     4. **Cek Status & Lock**:
        - Jika task berstatus `🟢 COMPLETED`, tanyakan apakah user ingin menjalankan ulang (*re-run*).
        - Jika task berstatus `🔵 IN PROGRESS` dan lock file aktif (< 30 menit), konfirmasi sebelum mengambil alih dari sesi lain.
     5. **Identifikasi Master Tracker**:
        - Temukan Master Tracker (`tasks/00-master-tracker-*.md`) yang mendaftarkan `${TARGET_ID}` agar update status tersinkronisasi dengan benar.

### Step 1.5: Atomic Claim, File-Overlap Guard & Task Locking
Sebelum agen atau subagent mulai mengedit kode:
1. Buat lock file di `tasks/.locks/<task-id>.lock` berisi timestamp ISO, nama worker, dan ID sesi:
   `echo "$(date -Iseconds) | worker:${WORKER_NAME} | session:${CONVERSATION_ID}" > tasks/.locks/<task-id>.lock`
2. **Cek Klaim File Antar Worker (`.imdo/claims.json`)**:
   - Sebelum menyentuh file apa pun, periksa apakah ada worker lain yang sedang memegang klaim `status: "active"` pada file/path yang sama atau tumpang tindih.
   - **JIKA ADA KONFLIK / OVERLAP**:
     - **DILARANG MENIMPA ATAU MENGEDIT FILE TERSEBUT**.
     - Catat konflik baru ke `.imdo/conflicts.json` (`id: "CFxx"`, `status: "open"`, `kind: "file_overlap"`, `target`, `workers`, `tasks`, `summary`).
     - Set status worker ini menjadi `blocked` (`waiting_on`) di `.imdo/workers.json`.
     - **Hentikan langkah edit** dan kirim notifikasi/ringkasan jelas ke user beserta 3 opsi penyelesaian untuk didiskusikan via `/discuss`:
       - `A)` Tunggu worker pemegang lock selesai terlebih dahulu (**WAIT**)
       - `B)` Pecah file/modul agar terisolasi per track (**SPLIT**)
       - `C)` Gabungkan kedua task ke 1 worker saja (**MERGE**)
   - **JIKA AMAN (tidak ada overlap)**:
     - Daftarkan daftar file yang akan diedit ke `.imdo/claims.json` (`status: "active"`, sertakan `title` singkat dan `updated_at`).
     - Untuk perbaikan **manual / ad-hoc** di luar `/do <id>` (mis. user mengetik *"coba perbaiki"* untuk mengatasi blocker), **WAJIB** ikat claim ke `task_id` terkait (mis. `C13` / `B08`) atau gunakan `task_id: "ADHOC-<slug>"` lengkap dengan `title` & `status: "active"` agar tetap terlihat di Kanban/Tasks bila koneksi terputus di tengah jalan.
     - Setelah task **benar-benar terverifikasi selesai** (`🟢 COMPLETED`), **WAJIB hapus / ubah klaim menjadi `released`** dari `.imdo/claims.json`.
3. Jika terdapat `.imdo/workers.json` / `.imdo/state.json`, tandai worker yang menjalankan task ini sebagai `working` (dengan `current_task: "<task-id>"`, `current_title`, `updated_at`) sehingga panel **Workers** dan **n8n Pipeline Graph** di Herdr Harness menampilkan progres secara langsung.
4. Segera perbarui status task tersebut di file task markdown (`tasks/<task-id>-*.md`) dan tabel Master Tracker terkait (`tasks/00-master-tracker-*.md`) menjadi:
   `🔵 IN PROGRESS`
5. Dengan demikian, jika sesi terminal lain menjalankan `/do` beberapa detik kemudian, sesi tersebut akan langsung melihat task & file lock ini dan tidak saling menimpa.

### Step 2: Eksekusi Tugas Terisolasi (Dual-Agent atau Single-Agent Sesuai Target)
- **Jika Menjalankan Pasangan Kasus A/B (Track A + Track B paralel)**:
  1. **Luncurkan Subagent A (Frontend Architect)** via `invoke_subagent`:
     - `Role`: `Frontend Architect`
     - `TypeName`: `self`
     - `Prompt`: Jalankan file task Track A terpilih (`tasks/Axx-*.md`). Patuhi isolasi file Frontend proyek, panduan `ui-ux-pro-max`, dan anti-AI-slop.
  2. **Luncurkan Subagent B (Backend Engineer)** via `invoke_subagent`:
     - `Role`: `Backend Engineer`
     - `TypeName`: `self`
     - `Prompt`: Jalankan file task Track B terpilih (`tasks/Bxx-*.md`). Patuhi isolasi file Backend proyek, Clean Architecture, dan pastikan data testing yang dibuat memiliki mekanisme cleanup pasca-test.
  3. **Reactive Wakeup**: Tunggu hingga kedua subagent selesai.

- **Jika Menjalankan Task Spesifik Kasus C (`/do <task-id>`)**:
  - **Isolasi Track Mutlak**:
    - Jika target adalah Track A (`A...`): HANYA luncurkan Subagent A (`Frontend Architect`). JANGAN menjalankan Track B atau menyentuh backend!
    - Jika target adalah Track B (`B...`): HANYA luncurkan Subagent B (`Backend Engineer`). JANGAN menjalankan Track A atau menyentuh frontend!
    - Jika target adalah Track C (`C...`): Jalankan verifikasi Track C saja.
  - Berikan prompt dengan path absolut file task (`file://...`) dan instruksikan subagent untuk **HANYA FOKUS pada acceptance criteria task `${TARGET_ID}` tersebut**, tanpa menyentuh fitur atau file di luar cakupan task.

### Step 3: Strict Completion Gate, Blocker Handling, Release Lock, & Quality Check
1. **Gerbang Selesai Mutlak (Zero Premature Done)**:
   - Task **HANYA** boleh diubah menjadi `🟢 COMPLETED` jika **SELURUH** kondisi berikut terpenuhi:
     - Semua perubahan kode sesuai acceptance criteria sudah tersimpan tanpa syntax error.
     - Formatter/linter, build check, dan **Core / Critical test suite** yang relevan benar-benar **LULUS** (bukan dilewati/gagal sebagian).
     - Tidak ada dependency / blocker dari task lain (mis. `A33` masih `PENDING` atau test backend gagal).
     - Tidak ada konflik terbuka di `.imdo/conflicts.json` terkait task ini.
2. **Jika Terhalang / Belum Selesai (Blocker, Test Gagal, atau Koneksi Terputus)**:
   - **DILARANG** menandai `🟢 COMPLETED`, dan **DILARANG** menghapus jejak task lalu sekadar mengembalikan worker ke `idle`!
   - Ubah status di file task (`tasks/<task-id>-*.md`) **dan** kolom Status Master Tracker (`tasks/00-master-tracker-*.md`) menjadi **`⛔ BLOCKED`** (jika tertahan dependency/error/test gagal) atau **`⚠️ INTERRUPTED`** (jika terhenti tengah jalan / kuota habis / terputus), dan tambahkan baris:
     `**Blocker**: <alasan singkat & apa yang harus diselesaikan dulu>`
   - Perbarui `.imdo/claims.json` agar status claim menjadi `"blocked"` / `"interrupted"` (dengan `blocker_reason`) — **jangan** dihapus sebagai selesai!
   - Catat event ke `.imdo/state.json` `events` (`status: "blocked"` / `"interrupted"`) agar langsung muncul di **Kanban**, **Logs**, dan `/list-tasks`.
   - Di tabel Master Tracker, selalu letakkan status di **kolom Status tersendiri** dan **JANGAN** menulis kata `COMPLETED`/`DONE`/`SELESAI` di kolom deskripsi task yang belum selesai.
2.5. **Verifier Auto-Spawn Follow-Up Task (WAJIB untuk Track C!)**:
   - Jika **Track C (Verifier)** menemukan error, test gagal, atau kebutuhan perubahan/tambahan di **Track A (Frontend)** atau **Track B (Backend)** — **DILARANG** hanya menulis saran teks lalu berhenti pasif!
   - Pindai angka ID tertinggi di folder `docs/improvements/YYYY-MM-DD_improvements/tasks/` lalu **otomatis buat file task baru** sesuai track yang harus memperbaiki:
     - Frontend → `A<max_A+1>-task-fix-<slug>.md`
     - Backend / API / DB / Test → `B<max_B+1>-task-fix-<slug>.md`
     - (Jika ada temuan di keduanya, buat file `Axx` dan `Bxx` terpisah — **jangan dicampur**!)
   - Header wajib di file task baru tersebut:
     ```markdown
     - **Track**: Track B (Backend Engineer)  # atau Track A
     - **Status**: `🟡 PENDING`
     - **Source Verifier Task**: <Cxx>
     - **Follow-Up For**: <Cxx>
     ```
     Cantumkan path file + nomor baris exact, kriteria selesai, dan perintah verifikasi.
   - Tambahkan baris task baru tersebut ke **Master Tracker terkait** (`00-master-tracker-*.md`) dengan status `` `🟡 PENDING` ``.
   - Catat event ke `.imdo/state.json` `events` (`kind: "task"`, `worker: "<VerifierName>"`, `node: "track_c"`, `task: "<newID>"`, `status: "queued"`, `message: "Spawned <newID> from <Cxx> verification findings"`).
   - Ubah status `<Cxx>` menjadi `⛔ BLOCKED` dengan `**Blocker**: Menunggu <newID> (<ringkasan singkat>)`, **lepas lockfile `<Cxx>.lock`** (agar tidak macet selamanya), set claim `<Cxx>` menjadi `blocked`, dan kembalikan status Verifier ke `idle` agar **Herdr Harness otomatis menugaskan `<newID>` ke worker Track A/B yang idle!**
   - Saat worker Track A/B selesai mengerjakan `<newID>` (seluruh verifikasi lulus), ubah `<newID>` ke `🟢 COMPLETED`, **dan** jika tidak ada lagi follow-up terbuka untuk `<Cxx>`, kembalikan status `<Cxx>` dari `⛔ BLOCKED` → `🟡 PENDING` (siap re-verify!).
3. **Jika 100% Lulus Verifikasi**:
   - Pastikan tidak ada file test baru yang duplikat untuk domain yang sama atau test kosmetik UI/CSS yang tertinggal (patuhi prinsip *1 Domain = 1 File Test*).
   - Hapus lock file: `rm -f tasks/.locks/<task-id>.lock`.
   - Hapus atau tandai `status: "released"` pada claim terkait di `.imdo/claims.json`.
   - Perbarui status task yang baru saja diselesaikan di:
     - File task masing-masing (`tasks/<task-id>-*.md`) dari `🔵 IN PROGRESS` / `⛔ BLOCKED` / `⚠️ INTERRUPTED` menjadi `🟢 COMPLETED` (hapus baris `**Blocker**` jika sudah beres).
     - File Master Tracker terkait (`tasks/00-master-tracker-*.md`) pada kolom Status tabel checklist menjadi `🟢 COMPLETED`.

### Step 3.5: Mandatory Post-Test Data Cleanup & Zero Collateral Damage Protocol
Jika eksekusi task melibatkan pengujian / verifikasi langsung yang membuat data dummy/testing (seperti akun test, transaksi uji coba, berkas upload sementara, token auth):
1. **Pembersihan Wajib Pasca-Pengujian**:
   - Seluruh data dummy atau artefak pengujian tersebut **WAJIB DIHAPUS SEGERA** setelah pengujian/verifikasi selesai dan dipastikan lulus.
2. **Isolasi Mutlak & Proteksi Data Lain (Zero Collateral Damage)**:
   - **Hanya hapus data uji yang dibuat**: Penghapusan HANYA boleh menargetkan ID spesifik atau path file yang dicatat saat pembuatan test.
   - **DILARANG KERAS MENGHAPUS DATA LAIN**: Dilarang keras melakukan `truncate`, query `DELETE FROM <table>` tanpa ID spesifik, atau wildcard file deletion (`rm -rf`) pada direktori bersama.

### Step 4: Laporan Ringkas, Sync Harness & Pause
Laporkan kepada pengguna:
- Task apa yang baru saja diselesaikan (dengan link markdown file) dan worker yang mengerjakannya.
- Rangkuman perubahan yang dilakukan.
- Perbarui `.imdo/state.json` (set worker kembali ke `idle` / `done`, catat `last_task`, `completed_at`, dan update node `track_a` / `track_b` / `track_c`).
- Task apa yang berikutnya pending atau sedang dikerjakan worker lain dalam antrean.
- Jika seluruh task pada topik ini (termasuk `Track C`) sudah `🟢 COMPLETED`, beri tahu pengguna untuk menjalankan **Deployer** (`/deployer`, `/release`, `/release-publish`, atau `/release-publish-mayor`) untuk merilis & memperbarui versi.
- Beri tahu pengguna bahwa mereka dapat mengetik `/do` lagi untuk melanjutkan ke task/pasangan berikutnya, atau me-review hasil saat ini.
