import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'home.dart';

class AboutScreen extends StatelessWidget {
  final bool standalone;

  const AboutScreen({super.key, this.standalone = false});

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
          children: [
            AppHeader(title: 'Tentang', onBack: () => _back(context)),
            const SizedBox(height: 20),
            const BrandMark(),
            const SizedBox(height: 12),
            Text(
              'PEMINDAIAN JAMUR DINDING · 2026',
              style: mono(8, w: FontWeight.w500, color: C.muted, ls: 0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'MOLD-S membantu menandai area jamur pada foto dinding. '
              'Aplikasi Flutter ini adalah prototipe antarmuka; deteksi '
              'dijalankan oleh server Python dengan model YOLOv8s.',
              style: sans(12, height: 1.6),
            ),
            const SizedBox(height: 20),
            const _Row('Model', 'YOLOv8s · Faster R-CNN (riset)'),
            const _Row('Dataset', 'AV-molds · 1.066 citra · 1 kelas'),
            const _Row('Kelas', 'mold'),
            const _Row('Inferensi', 'server lokal · 38 ms (GPU)'),
            const _Row('Penyimpanan', 'selama aplikasi berjalan'),
            const SizedBox(height: 20),
            Text('Teknologi', style: sans(12, w: FontWeight.w600)),
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: const [
                _Tech('Flutter'),
                _Tech('Dart'),
                _Tech('Python'),
                _Tech('YOLOv8'),
                _Tech('COCOeval'),
                _Tech('HTTP'),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: C.line),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Foto contoh berasal dari dataset AV-molds (CC BY 4.0). '
                'Kotak pada layar laporan diambil dari anotasi data uji, '
                'bukan prediksi model terlatih.',
                style: sans(9.5, color: C.muted, height: 1.55),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Alat bantu pemeriksaan, bukan diagnosis medis atau jaminan '
              'kondisi bangunan.',
              style: sans(9.5, color: C.muted, height: 1.5),
            ),
            const SizedBox(height: 18),
            Text('VERSI 1.0.0 · 2026', style: mono(8, color: C.muted, ls: 0.6)),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;

  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.lineSoft)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label.toUpperCase(), style: mono(7.5, color: C.muted, ls: 0.5)),
          ),
          Expanded(
            child: Text(value, style: sans(10.5, w: FontWeight.w500, height: 1.45)),
          ),
        ],
      ),
    );
  }
}

class _Tech extends StatelessWidget {
  final String label;
  const _Tech(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: mono(8, color: C.muted)),
    );
  }
}
