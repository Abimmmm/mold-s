import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'treatment.dart';

class ResultScreen extends StatelessWidget {
  final ScanResult result;
  final bool standalone;

  const ResultScreen({
    super.key,
    required this.result,
    this.standalone = false,
  });

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  void _save(BuildContext context) {
    final list = historyStore.value;
    final exists = list.any((e) => e.date == result.date && e.asset == result.asset);
    if (!exists) {
      historyStore.value = [result, ...list];
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(exists ? 'Sudah ada di riwayat' : 'Hasil disimpan ke riwayat')),
    );
  }

  void _share(BuildContext context) {
    Clipboard.setData(ClipboardData(
      text: 'MOLD-S · ${result.headline} · ${pct(result.areaPct)}% luas dinding',
    ));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ringkasan disalin')),
    );
  }

  void _again(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shades = const [C.ink, Color(0xFF57534A), Color(0xFF928C7E), Color(0xFFC3BCAB)];
    final total = result.areaPct == 0 ? 1.0 : result.areaPct;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 2, 22, 34),
          children: [
            PageHeader(
              title: 'Hasil deteksi',
              onBack: () => _back(context),
              actions: [
                IconButton(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_rounded, size: 19),
                  tooltip: 'Bagikan',
                ),
              ],
            ),
            const SizedBox(height: 4),
            AspectRatio(
              aspectRatio: 1,
              child: ScanPhoto(result: result, radius: 18),
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                const Tag('DINDING'),
                const SizedBox(width: 9),
                Text(
                  formatDate(result.date),
                  style: sans(9, w: FontWeight.w600, color: C.muted, ls: 1.2),
                ),
                const Spacer(),
                if (result.sample)
                  Text(
                    'CONTOH KELUARAN',
                    style: sans(8, w: FontWeight.w600, color: C.muted, ls: 1.1),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    result.headline,
                    style: sans(29, w: FontWeight.w600, height: 1.05, ls: -1.1),
                  ),
                ),
                const SizedBox(width: 8),
                ConfidenceRing(value: result.confidence),
              ],
            ),
            if (result.sample) ...[
              const SizedBox(height: 7),
              Text(
                'Kotak diambil dari anotasi data uji AV-molds, bukan prediksi model terlatih.',
                style: sans(10, color: C.muted, height: 1.45),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.line),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _cell('LUAS AREA', '${pct(result.areaPct)}%')),
                      const _CellDivider(),
                      Expanded(child: _cell('JUMLAH AREA', '${result.count}')),
                    ],
                  ),
                  const Divider(height: 1, color: C.line),
                  Row(
                    children: [
                      Expanded(child: _cell('WAKTU', '${result.ms} ms')),
                      const _CellDivider(),
                      Expanded(child: _cell('MODEL', result.model)),
                    ],
                  ),
                ],
              ),
            ),
            if (result.count > 0) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  Text('Sebaran area', style: sans(13.5, w: FontWeight.w600, ls: -0.2)),
                  const Spacer(),
                  Text(
                    '${pct(result.areaPct)}% dari foto',
                    style: sans(9.5, color: C.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < result.areas.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: math.max<int>(
                        1,
                        (result.areas[i].box.width *
                                result.areas[i].box.height /
                                total *
                                100)
                            .round(),
                      ),
                      child: Container(height: 6, color: shades[i % shades.length]),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < result.areas.length; i++)
                _AreaRow(index: i, area: result.areas[i], shade: shades[i % shades.length]),
            ] else ...[
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  border: Border.all(color: C.line),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Tidak ada area yang melewati ambang keyakinan. Coba foto lebih dekat atau dengan cahaya lebih terang.',
                  style: sans(11.5, color: C.muted, height: 1.55),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Material(
              color: C.card,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TreatmentScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: C.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TINDAKAN',
                              style: sans(8, w: FontWeight.w600, color: C.muted, ls: 1.4),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Bersihkan, keringkan, pantau.',
                              style: sans(14, w: FontWeight.w600, ls: -0.3),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Tiga langkah singkat untuk area ini',
                              style: sans(10.5, color: C.muted),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: C.line),
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Alat bantu, bukan diagnosis. Periksa manual sebelum perbaikan. '
              'Hasil bergantung pada kualitas foto dan model.',
              style: sans(10, color: C.muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            PillButton(
              label: 'Simpan ke riwayat',
              icon: Icons.bookmark_border_rounded,
              onTap: () => _save(context),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => _again(context),
                child: Text(
                  'Pindai lagi',
                  style: sans(12, w: FontWeight.w500, color: C.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: sans(8, w: FontWeight.w600, color: C.muted, ls: 1.2)),
          const SizedBox(height: 4),
          Text(value, style: sans(13.5, w: FontWeight.w600, ls: -0.2)),
        ],
      ),
    );
  }
}

class _CellDivider extends StatelessWidget {
  const _CellDivider();

  @override
  Widget build(BuildContext context) => Container(width: 1, color: C.line);
}

class _AreaRow extends StatelessWidget {
  final int index;
  final Area area;
  final Color shade;

  const _AreaRow({
    required this.index,
    required this.area,
    required this.shade,
  });

  @override
  Widget build(BuildContext context) {
    final score = (area.score * 100).round();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${index + 1}'.padLeft(2, '0'),
              style: sans(9, w: FontWeight.w500, color: C.muted),
            ),
          ),
          Container(width: 6, height: 6, color: shade),
          const SizedBox(width: 9),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Container(
                height: 2,
                color: C.line,
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (area.score).clamp(0.02, 1),
                  child: Container(color: shade),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text('$score%', style: sans(10, w: FontWeight.w600)),
          const SizedBox(width: 12),
          SizedBox(
            width: 48,
            child: Text(
              '${pct(area.box.width * area.box.height)}%',
              textAlign: TextAlign.right,
              style: sans(9.5, color: C.muted),
            ),
          ),
        ],
      ),
    );
  }
}
