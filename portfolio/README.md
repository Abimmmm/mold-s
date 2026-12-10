# Aset portofolio MOLD-S

`index.html` adalah versi halaman lengkap: judul, cerita, daftar kerja,
teknologi, dua sampul, empat layar, dan catatan. Buka langsung di browser.

Dua komposisi gambar, sengaja berbeda isi supaya tidak mengulang pola 3 ponsel
seperti proyek Sera-Z.

| Versi | File | Ukuran | Dipakai untuk |
|---|---|---|---|
| **Hero 16:9** | `cover.jpg` / `cover.png` | 1600×900 | Halaman `/project/mold-s` |
| **Kartu 4:3** | `cover-card.jpg` / `cover-card.png` | 1200×900 | Kartu di grid Work |

## Kenapa dua versi

- Kartu Work di situs memakai rasio sekitar **4:3**. Gambar lama 16:9 dipotong
  `object-fit: cover`, sehingga judul "MOLD-S" terpotong menjadi "OLD-S".
- `cover-card` sudah 4:3 dan semua teks berada di dalam **safe margin ±8%**,
  jadi aman di kartu.
- Isi kartu adalah **foto dinding beranotasi**, bukan tiga ponsel — beda dari
  kartu Sera-Z.
- Hero halaman memakai **satu ponsel yang menimpa foto bukti**, bukan barisan
  tiga ponsel.

## Pasang di situs

1. Ganti thumbnail kartu MOLD-S dengan `cover-card.jpg`.
2. Ganti hero halaman project dengan `cover.jpg`.
3. Kalau container tetap memotong, set:

```css
img { object-fit: cover; object-position: center; }
```

Jangan pakai `cover.png` lama (tiga ponsel); file itu sudah diganti.

## Kalau CMS hanya punya satu gambar

Pakai **`cover-card.jpg`**. Kartu Work (rasio 1,335) akan pas tanpa potong;
hero halaman (rasio 1,60) hanya memotong atas/bawah sekitar 75 px, dan semua
teks penting sudah di dalam safe margin. Jangan pakai `cover.jpg` untuk kartu,
karena sisi kiri/kanannya akan terpotong 25% dan judulnya hilang.

## Layar

`screens/01-home.png`, `02-result.png`, `03-treatment.png`, `04-history.png`
(780×1688, rasio 390×844 @2x).
