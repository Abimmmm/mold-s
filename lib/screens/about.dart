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
          padding: const EdgeInsets.fromLTRB(22, 2, 22, 36),
          children: [
            PageHeader(title: 'Tentang', onBack: () => _back(context)),
            const SizedBox(height: 22),
            Text('MOLD-S', style: sans(34, w: FontWeight.w700, ls: 3)),
            const SizedBox(height: 6),
            Text(
              'Pemindaian jamur dinding  ·  2026',
              style: sans(11, color: C.muted, ls: 0.4),
            ),
            const SizedBox(height: 20),
            Text(
              'MOLD-S membantu menandai area jamur pada foto dinding. '
              'Aplikasi Flutter ini adalah prototipe antarmuka; deteksi '
              'dijalankan oleh server Python dengan model YOLOv8s.',
              style: sans(13, height: 1.65, color: C.ink),
            ),
            const SizedBox(height: 24),
            const _Row('Model', 'YOLOv8s · Faster R-CNN (riset)'),
            const _Row('Dataset', 'AV-molds · 1.066 citra · 1 kelas'),
            const _Row('Kelas', 'mold'),
            const _Row('Inferensi', 'server lokal · 38 ms (GPU)'),
            const _Row('Riwayat', 'selama aplikasi berjalan'),
            const SizedBox(height: 24),
            Text('Teknologi', style: sans(12, w: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: const [
                _Tech('Flutter'),
                _Tech('Dart'),
                _Tech('Python'),
                _Tech('YOLOv8'),
                _Tech('COCOeval'),
                _Tech('HTTP'),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Foto contoh berasal dari dataset AV-molds (CC BY 4.0). '
              'Kotak pada layar hasil diambil dari anotasi data uji, bukan '
              'prediksi model terlatih.',
              style: sans(10.5, color: C.muted, height: 1.55),
            ),
            const SizedBox(height: 12),
            Text(
              'Alat bantu pemeriksaan, bukan diagnosis medis atau jaminan '
              'kondisi bangunan.',
              style: sans(10.5, color: C.muted, height: 1.55),
            ),
            const SizedBox(height: 24),
            Text('Versi 1.0.0 · 2026', style: sans(9.5, color: C.muted, ls: 1)),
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
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(label, style: sans(10.5, color: C.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: sans(11.5, w: FontWeight.w500, height: 1.4),
            ),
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(label, style: sans(10, w: FontWeight.w500, color: C.muted)),
    );
  }
}
