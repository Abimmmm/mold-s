import 'dart:typed_data';
import 'dart:ui';

class Area {
  final Rect box; // normalized 0..1
  final double score;

  const Area(this.box, this.score);
}

class ScanResult {
  final String? asset;
  final Uint8List? bytes;
  final DateTime date;
  final List<Area> areas;
  final int ms;
  final String model;
  final bool sample;

  const ScanResult({
    this.asset,
    this.bytes,
    required this.date,
    required this.areas,
    required this.ms,
    this.model = 'YOLOv8s',
    this.sample = false,
  });

  int get count => areas.length;

  double get areaPct =>
      areas.fold<double>(0, (s, a) => s + a.box.width * a.box.height);

  double get confidence => areas.isEmpty
      ? 0
      : areas.fold<double>(0, (s, a) => s + a.score) / areas.length;

  String get headline =>
      count == 0 ? 'Tidak ada area jamur' : '$count area terindikasi';
}

Area a(double x, double y, double w, double h, double score) =>
    Area(Rect.fromLTWH(x, y, w, h), score);

final demoMain = ScanResult(
  asset: 'assets/images/scan_main.jpg',
  date: DateTime(2026, 12, 10, 9, 41),
  ms: 38,
  sample: true,
  areas: [
    a(0.3055, 0.1742, 0.3063, 0.3086, 0.87),
    a(0.6211, 0.1695, 0.2156, 0.3195, 0.78),
    a(0.4766, 0.4617, 0.2836, 0.2586, 0.69),
  ],
);

final demoSecond = ScanResult(
  asset: 'assets/images/scan_second.jpg',
  date: DateTime(2026, 12, 8, 16, 20),
  ms: 41,
  sample: true,
  areas: [
    a(0.9414, 0.5813, 0.1133, 0.8359, 0.82),
    a(0.8250, 0.5711, 0.1133, 0.6063, 0.69),
    a(0.7133, 0.6055, 0.1055, 0.3914, 0.57),
  ],
);

final demoCorner = ScanResult(
  asset: 'assets/images/scan_corner.jpg',
  date: DateTime(2026, 12, 6, 11, 3),
  ms: 34,
  sample: true,
  areas: [
    a(0.3688, 0.3148, 0.3336, 0.1602, 0.78),
  ],
);

final demoCeiling = ScanResult(
  asset: 'assets/images/scan_ceiling.jpg',
  date: DateTime(2026, 11, 29, 8, 12),
  ms: 36,
  sample: true,
  areas: [
    a(0.5563, 0.3844, 0.0805, 0.1859, 0.66),
  ],
);

final historyDemo = [demoMain, demoSecond, demoCorner];

const tips = [
  (
    '01',
    'Bidik tegak lurus',
    'Jaga jarak sekitar satu meter. Sertakan sudut ruangan bila ada.',
  ),
  (
    '02',
    'Cahaya cukup',
    'Nyalakan lampu. Hindari bayangan tajam dan pantulan jendela.',
  ),
  (
    '03',
    'Periksa hasil',
    'Simpan temuan, lalu ulangi di bidang dinding lain di ruangan yang sama.',
  ),
];
