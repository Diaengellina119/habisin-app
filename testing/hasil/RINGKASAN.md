# Ringkasan Pengujian Habisin

Batch 0 selesai: perangkat, versi, server, basis data, akun uji, dan skrip awal sudah disiapkan. Belum ada skenario yang dijalankan.

| ID | status | durasi |
|---|---|---|
| F1 | TIDAK_DIJALANKAN | - |
| F2 | TIDAK_DIJALANKAN | - |
| F3 | TIDAK_DIJALANKAN | - |
| F4 | TIDAK_DIJALANKAN | - |
| F5 | TIDAK_DIJALANKAN | - |
| F6 | TIDAK_DIJALANKAN | - |
| F7 | TIDAK_DIJALANKAN | - |
| F8 | TIDAK_DIJALANKAN | - |
| F9 | TIDAK_DIJALANKAN | - |
| F10 | TIDAK_DIJALANKAN | - |
| F11 | TIDAK_DIJALANKAN | - |
| F12 | TIDAK_DIJALANKAN | - |
| F13 | TIDAK_DIJALANKAN | - |
| F14 | TIDAK_DIJALANKAN | - |
| F15 | TIDAK_DIJALANKAN | - |
| F16 | TIDAK_DIJALANKAN | - |
| F17 | TIDAK_DIJALANKAN | - |
| F18 | TIDAK_DIJALANKAN | - |
| F19 | TIDAK_DIJALANKAN | - |
| F20 | TIDAK_DIJALANKAN | - |
| F21 | TIDAK_DIJALANKAN | - |
| F22 | TIDAK_DIJALANKAN | - |
| F23 | TIDAK_DIJALANKAN | - |
| F24 | TIDAK_DIJALANKAN | - |
| F25 | TIDAK_DIJALANKAN | - |
| F26 | TIDAK_DIJALANKAN | - |
| F27 | TIDAK_DIJALANKAN | - |
| F28 | TIDAK_DIJALANKAN | - |
| F29 | TIDAK_DIJALANKAN | - |
| F30 | TIDAK_DIJALANKAN | - |
| F31 | TIDAK_DIJALANKAN | - |
| F32 | TIDAK_DIJALANKAN | - |
| F33 | TIDAK_DIJALANKAN | - |
| F34 | TIDAK_DIJALANKAN | - |
| F35 | TIDAK_DIJALANKAN | - |
| F36 | TIDAK_DIJALANKAN | - |
| A1 | TIDAK_DIJALANKAN | - |
| A2 | TIDAK_DIJALANKAN | - |
| A3 | TIDAK_DIJALANKAN | - |
| A4 | TIDAK_DIJALANKAN | - |
| A5 | TIDAK_DIJALANKAN | - |
| A6 | TIDAK_DIJALANKAN | - |
| A7 | TIDAK_DIJALANKAN | - |
| A8 | TIDAK_DIJALANKAN | - |
| A9 | TIDAK_DIJALANKAN | - |
| A10 | TIDAK_DIJALANKAN | - |
| A11 | TIDAK_DIJALANKAN | - |
| A12 | TIDAK_DIJALANKAN | - |
| A13 | TIDAK_DIJALANKAN | - |
| A14 | TIDAK_DIJALANKAN | - |
| A15 | TIDAK_DIJALANKAN | - |
| A16 | TIDAK_DIJALANKAN | - |
| A17 | TIDAK_DIJALANKAN | - |
| A18 | TIDAK_DIJALANKAN | - |
| A19 | TIDAK_DIJALANKAN | - |
| A20 | TIDAK_DIJALANKAN | - |
| A21 | TIDAK_DIJALANKAN | - |
| A22 | TIDAK_DIJALANKAN | - |
| A23 | TIDAK_DIJALANKAN | - |
| A24 | TIDAK_DIJALANKAN | - |
| A25 | TIDAK_DIJALANKAN | - |
| A26 | TIDAK_DIJALANKAN | - |
| A27 | TIDAK_DIJALANKAN | - |
| A28 | TIDAK_DIJALANKAN | - |
| A29 | TIDAK_DIJALANKAN | - |
| A30 | TIDAK_DIJALANKAN | - |
| A31 | TIDAK_DIJALANKAN | - |
| N1 | TIDAK_DIJALANKAN | - |
| N2 | TIDAK_DIJALANKAN | - |
| N3 | TIDAK_DIJALANKAN | - |
| N4 | TIDAK_DIJALANKAN | - |
| N5 | TIDAK_DIJALANKAN | - |
| N6 | TIDAK_DIJALANKAN | - |
| N7 | TIDAK_DIJALANKAN | - |

## Catatan batch 0

- Cabang: `feat/testing` dari `main` (komit aplikasi `408f18d`).
- Komit skrip: `1293581`; hash dicatat di `testing/README.md`.
- HP: `M2101K7BNY`, Android 13, API 33, satu perangkat `device`.
- Server: PID launcher `12396`; `GET /api/catalog/version` -> 200.
- Basis data: `habisin` (environment `local`, MySQL) dipakai sesuai persetujuan pengguna; `.env.testing` tidak ada.
- Akun uji dibuat lewat `/api/register` -> 201; kredensial di `testing/.akun_uji.local` (terabaikan git).
- `HABISIN_API_KEY` belum diset: A22 dan A24 berisiko `TIDAK_DAPAT_DIUJI` bila kunci tidak disediakan.
- Rute `/api/password` (A29-A31) tidak ada; rute yang tersedia adalah `/api/change-password` POST.
  Sesuai bagian 8 butir 4, ini akan ditandai `TIDAK_DAPAT_DIUJI`, bukan ditebak.
- Tidak ada `migrate:fresh`, `pm clear`, uninstall, atau `git push` yang dijalankan.
