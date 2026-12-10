# MOLD-S

AI wall-mold detection / mobile app / 2026

![Kartu portofolio](portfolio/cover-card.png)

![Hero portofolio](portfolio/cover.png)

## Deskripsi singkat

MOLD-S mengubah foto dinding menjadi laporan area jamur: kotak bernomor,
keyakinan tiap area, luas permukaan, dan langkah penanganan singkat.

## The story behind it

Jamur dinding jarang terlihat sebagai masalah sampai bercaknya melebar. Pemeriksaan
manual bergantung pada siapa yang melihat, dari sudut mana, dan dengan cahaya
seperti apa — sulit dibandingkan antarwaktu. Saya ingin membuat pemeriksaan
pertama bisa diulang: satu foto, area yang ditandai, dan catatan yang bisa dibuka
lagi.

MOLD-S membaca satu foto dinding, menandai bercak yang terindikasi jamur, lalu
menampilkan keyakinan, luas permukaan, dan langkah penanganan singkat. Untuk
skripsi, saya membandingkan **YOLOv8s** dan **Faster R-CNN ResNet-50-FPN** pada
dataset AV-molds (1.145 citra, satu kelas `mold`) dengan **COCOeval yang sama**.
Setelah duplikat dibuang, tersisa 1.066 citra; split 70/20/10 dibekukan. Faster
R-CNN lebih tinggi mAP@0,5 (0,207 vs 0,173) dan recall, tetapi YOLOv8s **5,5×
lebih cepat** (12,7 vs 69,5 ms per citra di T4) dan precision/F1 lebih tinggi
pada ambang 0,25. Dengan tiga seed, selisih mAP belum signifikan (p = 0,15) —
jadi aplikasi memakai YOLOv8s untuk kecepatan, bukan karena mengklaim akurasi
tertinggi.

Aplikasi Flutter-nya mengirim foto ke server Python lokal dan menampilkan
laporan. Antarmuka memakai bahasa lembar survei: kertas hangat, hijau pinus untuk
aksi, terakota untuk temuan, label monospace, tabel area, dan meter keyakinan.
Tujuannya satu: bisa dibaca sambil berdiri di depan dinding.

## What I did

- Membersihkan dataset: satu kelas `mold`, dedup dHash, split berkelompok
  70/20/10, ekspor YOLO + COCO.
- Melatih dan membandingkan YOLOv8s vs Faster R-CNN (3 seed, 640 px, COCOeval
  yang sama).
- Membangun endpoint deteksi Python dan klien HTTP di Flutter.
- Mendesain tujuh layar: ringkasan, pindai, analisis, laporan, tindakan,
  riwayat, tentang.
- Menyiapkan dua komposisi portofolio: kartu 4:3 dan hero 16:9.
- Menguji: `flutter analyze` bersih, widget test lulus, build web, tangkapan
  layar pada lebar 390 px.

## Technologies used

Flutter · Dart · Python · YOLOv8s · Faster R-CNN · COCOeval · HTTP · image_picker

## Screens

| Beranda | Laporan |
|---|---|
| ![Beranda](portfolio/screens/01-home.png) | ![Laporan](portfolio/screens/02-result.png) |

| Tindakan | Riwayat |
|---|---|
| ![Tindakan](portfolio/screens/03-treatment.png) | ![Riwayat](portfolio/screens/04-history.png) |

**Beranda** — ringkasan dinding, panel pindai, empat statistik, tabel pemeriksaan
terakhir. **Laporan** — kotak bernomor, meter keyakinan, luas area, tabel rincian.
**Tindakan** — protokol tiga langkah: bersihkan, keringkan, pantau. **Riwayat** —
arsip laporan dengan filter temuan.

## Catatan

Prototipe. Kotak pada layar contoh berasal dari anotasi data uji AV-molds, bukan
prediksi model terlatih. Deteksi sungguhan memerlukan bobot YOLO di
`server/weights/best.pt`. Bukan diagnosis medis atau jaminan kondisi bangunan.

## Links

- Repo: https://github.com/Abimmmm/mold-s
- Demo: https://abimmmm.github.io/mold-s/
