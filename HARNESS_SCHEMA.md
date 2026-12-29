# IMDO Harness State Schema (`.imdo/`)

Dokumen ini mendefinisikan kontrak data JSON di folder `.imdo/` pada root proyek agar **IMDO Skills (CLI)** dan **IMDO Herdr Harness (Desktop UI)** selalu sinkron secara real-time tanpa konflik.

## Struktur Folder `.imdo/`

```text
.imdo/
├── notes.json         # Catatan mentah pengguna & status triase
├── discussions.json   # Hasil /discuss beserta opsi jawaban A/B/C & pilihan user
├── workers.json       # Daftar worker/agent dengan nama custom, peran, dan jumlah
├── claims.json        # Daftar file/modul yang sedang diklaim aktif oleh tiap worker
├── conflicts.json     # Log bentrokan file/task antar worker untuk didiskusikan user
└── state.json         # Snapshot pipeline n8n, versi rilis, dan riwayat deploy
```

## 1. `.imdo/notes.json`
```json
{
  "version": 1,
  "notes": [
    {
      "id": "N01",
      "title": "Export laporan transaksi",
      "body": "Catatan mentah untuk perbaikan...",
      "priority": "high",
      "tags": ["export"],
      "status": "raw | discussing | decided | planned | done",
      "discussion_id": "D01",
      "topic_slug": "export-laporan",
      "created_at": "2026-12-30T02:30:00+07:00",
      "updated_at": "2026-12-30T02:30:00+07:00"
    }
  ]
}
```

## 2. `.imdo/discussions.json`
```json
{
  "version": 1,
  "discussions": [
    {
      "id": "D01",
      "note_id": "N01",
      "topic": "Export Laporan Transaksi",
      "slug": "export-laporan",
      "status": "awaiting_user | decided | planned",
      "summary": "Ringkasan analisis sistem.",
      "affected_areas": ["frontend", "backend"],
      "questions": [
        {
          "id": "Q1",
          "prompt": "Pilih arsitektur export?",
          "category": "architecture",
          "options": [
            {
              "key": "A",
              "label": "Sync Streaming",
              "description": "Langsung stream file dari server.",
              "pros": "Sederhana & cepat",
              "cons": "Batas < 10rb baris",
              "recommended": true
            }
          ],
          "selected": "A",
          "custom_note": ""
        }
      ],
      "created_at": "2026-12-30T02:35:00+07:00",
      "updated_at": "2026-12-30T02:36:00+07:00"
    }
  ]
}
```

## 3. `.imdo/workers.json`
```json
{
  "version": 1,
  "workers": [
    { "id": "w-analyst-1", "name": "Dhisa", "role": "analyst", "track": "discuss", "label": "Lead Analyst", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#a78bfa" },
    { "id": "w-analyst-2", "name": "Gendhis", "role": "analyst", "track": "discuss", "label": "System Analyst", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#c084fc" },
    { "id": "w-fe-1", "name": "Nanas", "role": "worker", "track": "A", "label": "Frontend Architect", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#22d3ee" },
    { "id": "w-fe-2", "name": "Kael", "role": "worker", "track": "A", "label": "UI Engineer", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#38bdf8" },
    { "id": "w-be-1", "name": "Glo", "role": "worker", "track": "B", "label": "Backend Architect", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#facc15" },
    { "id": "w-be-2", "name": "Bima", "role": "worker", "track": "B", "label": "API Engineer", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#fb923c" },
    { "id": "w-verify-1", "name": "Raka", "role": "verifier", "track": "C", "label": "Lead Verifier", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#fb7185" },
    { "id": "w-deployer-1", "name": "Sora", "role": "deployer", "track": "deploy", "label": "Release Deployer", "command": ["agy"], "status": "idle", "current_task": null, "current_title": null, "terminal": null, "color": "#a3e635" }
  ]
}
```

## 4. `.imdo/state.json`
```json
{
  "version": 1,
  "current_version": "v1.0",
  "pipeline": {
    "raw_note": "idle",
    "discuss": "idle",
    "options": "idle",
    "planner": "idle",
    "track_a": "idle",
    "track_b": "idle",
    "track_c": "idle",
    "deployer": "idle"
  },
  "events": [
    {
      "id": "EV12AB",
      "at": "2026-12-30T02:40:00+07:00",
      "kind": "note | discuss | task | conflict | deploy",
      "worker": "Nanas",
      "node": "track_a",
      "task": "A01",
      "model": "Helium Med",
      "status": "dispatched | working | blocked | completed",
      "message": "Assigned A01: Implementasi UI export",
      "prompt": "Ringkasan/prompt inti yang dikirim ke worker (maks 600 karakter)"
    }
  ],
  "releases": []
}
```

## 5. `.imdo/claims.json` (File-Level Lock & Anti-Collision)
```json
{
  "version": 1,
  "claims": [
    {
      "task_id": "A01",
      "worker": "Kael",
      "track": "A",
      "files": ["src/components/ExportModal.tsx", "src/pages/Reports.tsx"],
      "status": "active",
      "claimed_at": "2026-12-30T02:45:00+07:00"
    }
  ]
}
```

## 6. `.imdo/conflicts.json` (Conflict Queue -> Bahan `/discuss`)
```json
{
  "version": 1,
  "conflicts": [
    {
      "id": "CF01",
      "status": "open",
      "kind": "file_overlap",
      "target": "src/shared/api.ts",
      "workers": ["Kael", "Nora"],
      "tasks": ["A01", "B02"],
      "summary": "Kael (Track A) dan Nora (Track B) sama-sama perlu mengubah src/shared/api.ts.",
      "resolution": null,
      "created_at": "2026-12-30T02:46:00+07:00"
    }
  ]
}
```

## 7. Sinkronisasi Kanban dengan `docs/improvements/`
Harness membaca task langsung dari `docs/improvements/YYYY-MM-DD_improvements/tasks/*.md` dan memetakan kolom Kanban secara otomatis:
- **Notes**: `.imdo/notes.json` (`status: "raw"`)
- **Discuss**: `.imdo/discussions.json` (`status: "awaiting_user"`) + notes (`discussing`)
- **Ready / Todo**: task `Axx` / `Bxx` (`🟡 PENDING`) + discussions (`decided`)
- **In Progress**: task `Axx` / `Bxx` (`🔵 IN PROGRESS`)
- **Verify (C)**: task `Cxx` (`🟡 PENDING` / `🔵 IN PROGRESS`)
- **Done / Deploy**: task (`🟢 COMPLETED`) & rilis terbaru dari **Deployer**
