---
name: notes
description: Capture, list, prioritize, and triage raw improvement notes before discussion. Activates when the user types `/notes`, `/notes add <text>`, `/notes list`, or asks to save raw ideas/bugs/feedback into the IMDO workflow for `/discuss`.
---

# /notes - Raw Improvement Notes Inbox & Triage

Skill ini mengelola **Notes Inbox** — tempat menyimpan catatan mentah pengguna (ide fitur, keluhan bug, refaktor, masukan UX) sebelum diproses oleh Lead System Analyst di tahap `/discuss`.

Seluruh catatan disimpan secara terstruktur di `.imdo/notes.json` (source of truth untuk **Herdr Harness** / dashboard) serta ringkasan opsional di `docs/notes/README.md` agar tetap terbaca manusia.

---

## 1. Command Modes

| Perintah | Aksi |
| :--- | :--- |
| `/notes` atau `/notes list` | Tampilkan semua catatan mentah beserta status (`raw`, `discussing`, `decided`, `planned`, `done`), prioritas, dan ID. |
| `/notes add <catatan>` | Tambah catatan mentah baru ke `.imdo/notes.json` dengan status `raw`. |
| `/notes triage` | Urutkan dan sarankan catatan mana yang paling siap diproses ke `/discuss`. |
| `/notes done <id>` | Tandai catatan selesai (sudah diimplementasi atau tidak diperlukan). |

---

## 2. Schema `.imdo/notes.json`

```json
{
  "version": 1,
  "notes": [
    {
      "id": "N01",
      "title": "Export laporan transaksi ke PDF & Excel",
      "body": "Catatan mentah user: admin susah rekap bulanan, perlu tombol export filter tanggal + logo.",
      "priority": "high",
      "tags": ["export", "reporting"],
      "status": "raw",
      "discussion_id": null,
      "topic_slug": null,
      "created_at": "2026-12-30T02:30:00+07:00",
      "updated_at": "2026-12-30T02:30:00+07:00"
    }
  ]
}
```

### Status Lifecycle
- `raw`: Catatan mentah baru, belum didiskusikan.
- `discussing`: Sedang diproses oleh `/discuss` (menunggu user memilih opsi jawaban).
- `decided`: Seluruh opsi keputusan sudah dipilih user; siap dijalankan `/improvements`.
- `planned`: PRD, Master Tracker, dan Sub-Tasks (`Axx`, `Bxx`, `Cxx`) sudah dibuat.
- `done`: Seluruh task selesai & diverifikasi / dirilis oleh **Deployer**.

---

## 3. Execution Protocol

1. **Pastikan direktori `.imdo/` ada**: Buat `.imdo/notes.json` jika belum ada (format valid JSON UTF-8).
2. **Penomoran ID Unik**: Gunakan format `N01`, `N02`, ..., `N10`, melanjutkan angka tertinggi yang ada (tidak pernah reset/duplikat).
3. **Sinkronisasi Harness**: Setiap kali menambah/mengubah catatan, tulis ulang `.imdo/notes.json` secara rapi (pretty-printed 2 spaces) agar panel **Notes & Discuss** di Herdr Harness langsung ter-update.
4. **Handoff ke `/discuss`**: Setelah menambahkan catatan baru, sarankan perintah lanjutan:
   > *"Ketik `/discuss N01` untuk memproses catatan ini menjadi analisis & opsi keputusan yang bisa kamu pilih."*
