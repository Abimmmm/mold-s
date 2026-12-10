# MOLD-S

**AI wall-mold detection / mobile app / 2026**

![MOLD-S](cover.png)

## The story behind it

MOLD-S adalah aplikasi mobile untuk memindai jamur pada dinding dan mengubah
foto menjadi daftar area yang perlu ditangani. Pengguna memotret satu bidang
dinding; aplikasi menandai bercak yang terindikasi jamur, menampilkan
keyakinan tiap area, luas permukaan yang terdampak, lalu menyusun langkah
penanganan singkat.

Model deteksi berasal dari eksperimen skripsi yang membandingkan YOLOv8s dan
Faster R-CNN pada dataset AV-molds (1.066 citra, satu kelas `mold`). Aplikasi
Flutter mengirim foto ke server Python lokal dan menampilkan hasilnya. Antarmuka
dirancang seperti lembar survei bangunan: monokrom, tipografi editorial, dan
foto sebagai bukti utama.

Saya mengerjakan pipeline data dan pembersihan dataset, perbandingan model,
integrasi endpoint deteksi, desain antarmuka, serta pengujian alur pemindaian
dan riwayat.

## Technologies used

`Flutter` `Dart` `Python` `YOLOv8s` `COCOeval` `Computer Vision` `HTTP`

## Links

- Source: https://github.com/Abimmmm/mold-s
- Demo build: _(tambahkan URL hosting bila tersedia)_

## Screens

| | |
|---|---|
| ![Beranda](screens/01-home.png) | ![Hasil](screens/02-result.png) |
| ![Tindakan](screens/03-treatment.png) | ![Riwayat](screens/04-history.png) |

## Catatan

Prototipe. Kotak pada layar contoh berasal dari anotasi data uji AV-molds,
bukan prediksi model terlatih. Deteksi sungguhan memerlukan bobot YOLO di
`server/weights/best.pt`. Bukan diagnosis medis atau jaminan kondisi bangunan.
