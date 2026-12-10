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
      SnackBar(content: Text(exists ? 'Sudah ada di laporan' : 'Laporan disimpan')),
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
    final shades = const [C.clay, Color(0xFFC9775F), Color(0xFFE1AE9C)];
    final total = result.areaPct == 0 ? 1.0 : result.areaPct;
    final alert = result.count > 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
          children: [
            AppHeader(
              title: 'Laporan',
              onBack: () => _back(context),
              actions: [
                IconButton(
                  onPressed: () => _share(context),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  tooltip: 'Bagikan',
                ),
              ],
            ),
            const SizedBox(height: 4),
            AspectRatio(
              aspectRatio: 1,
              child: ScanPhoto(result: result, radius: 10),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'BERKAS 012  ·  ${formatDate(result.date)}  ·  '
                  '${result.date.hour.toString().padLeft(2, '0')}.'
                  '${result.date.minute.toString().padLeft(2, '0')}',
                  style: mono(7.5, color: C.muted, ls: 0.4),
                ),
                const Spacer(),
                if (result.sample) const Tag('CONTOH'),
              ],
            ),
            const SizedBox(height: 17),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${result.count}',
                  style: sans(42, w: FontWeight.w600, height: 0.9, ls: -2),
                ),
                const SizedBox(width: 7),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    result.count == 0 ? 'area' : 'area terindikasi',
                    style: sans(13, w: FontWeight.w500, color: C.muted),
                  ),
                ),
                const Spacer(),
                StatusChip(
                  alert ? 'PERLU TINDAKAN' : 'BERSIH',
                  alert: alert,
                  empty: !alert,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Meter(
              value: result.confidence,
              label: 'KEYAKINAN RATA-RATA',
              alert: alert,
            ),
            if (result.sample) ...[
              const SizedBox(height: 10),
              Text(
                'Kotak berasal dari anotasi data uji AV-molds, bukan prediksi model terlatih.',
                style: sans(9.5, color: C.muted, height: 1.45),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: C.line),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _cell('LUAS AREA', '${pct(result.areaPct)}%')),
                      const _CellDivider(),
                      Expanded(child: _cell('JUMLAH', '${result.count} area')),
                    ],
                  ),
                  const Divider(height: 1, color: C.lineSoft),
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
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('Rincian area', style: sans(13, w: FontWeight.w600)),
                  const Spacer(),
                  Text(
                    '${pct(result.areaPct)}% dari foto',
                    style: mono(8, color: C.muted),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Row(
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
                        child: Container(height: 5, color: shades[i % shades.length]),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: C.line),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
                      decoration: const BoxDecoration(
                        color: C.sand,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(7)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 26, child: Text('NO', style: mono(7.5, w: FontWeight.w600))),
                          Expanded(child: Text('KEYAKINAN', style: mono(7.5, w: FontWeight.w600))),
                          SizedBox(
                            width: 56,
                            child: Text(
                              'LUAS',
                              textAlign: TextAlign.right,
                              style: mono(7.5, w: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var i = 0; i < result.areas.length; i++)
                      _AreaRow(
                        index: i,
                        area: result.areas[i],
                        shade: shades[i % shades.length],
                        last: i == result.areas.length - 1,
                      ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  border: Border.all(color: C.line),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Tidak ada area yang melewati ambang keyakinan. Coba foto lebih dekat atau dengan cahaya lebih terang.',
                  style: sans(10.5, color: C.muted, height: 1.5),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Material(
              color: C.card,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TreatmentScreen()),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(width: 3, height: 62, color: C.clay),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('TINDAKAN', style: mono(7.5, w: FontWeight.w600, color: C.clay, ls: 0.8)),
                              const SizedBox(height: 4),
                              Text(
                                'Bersihkan, keringkan, pantau.',
                                style: sans(13, w: FontWeight.w600, ls: -0.2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: C.muted),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Alat bantu, bukan diagnosis. Periksa manual sebelum perbaikan.',
              style: sans(9.5, color: C.muted, height: 1.5),
            ),
            const SizedBox(height: 18),
            ActionButton(
              label: 'Simpan laporan',
              icon: Icons.bookmark_border_rounded,
              onTap: () => _save(context),
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => _again(context),
                child: Text('Pindai lagi', style: mono(9.5, w: FontWeight.w500, color: C.muted)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: mono(7.5, w: FontWeight.w500, ls: 0.7)),
          const SizedBox(height: 3),
          Text(value, style: sans(12.5, w: FontWeight.w600, ls: -0.1)),
        ],
      ),
    );
  }
}

class _CellDivider extends StatelessWidget {
  const _CellDivider();

  @override
  Widget build(BuildContext context) => Container(width: 1, color: C.lineSoft);
}

class _AreaRow extends StatelessWidget {
  final int index;
  final Area area;
  final Color shade;
  final bool last;

  const _AreaRow({
    required this.index,
    required this.area,
    required this.shade,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    final score = (area.score * 100).round();
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: C.lineSoft)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${index + 1}'.padLeft(2, '0'),
              style: mono(8, color: C.muted),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 3,
                      color: C.lineSoft,
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: area.score.clamp(0.02, 1),
                        child: Container(color: shade),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                SizedBox(
                  width: 30,
                  child: Text('$score%', style: mono(8, w: FontWeight.w500, color: C.ink)),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(
              '${pct(area.box.width * area.box.height)}%',
              textAlign: TextAlign.right,
              style: mono(8, color: C.muted),
            ),
          ),
        ],
      ),
    );
  }
}
