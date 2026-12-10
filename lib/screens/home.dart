import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'about.dart';
import 'history.dart';
import 'result.dart';
import 'scan.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _scan(BuildContext c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => const ScanScreen()),
      );

  void _history(BuildContext c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => const HistoryScreen()),
      );

  void _result(BuildContext c, ScanResult r) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => ResultScreen(result: r)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
          children: [
            AppHeader(
              brand: true,
              actions: [
                const StatusChip('DEMO', empty: true),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: C.line),
                    ),
                    child: Text('A', style: sans(11, w: FontWeight.w600)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'KAMIS · 10 DESEMBER 2026',
              style: mono(8.5, w: FontWeight.w500, ls: 0.9),
            ),
            const SizedBox(height: 6),
            Text(
              'Ringkasan dinding',
              style: sans(26, w: FontWeight.w600, ls: -0.9),
            ),
            const SizedBox(height: 3),
            Text(
              '2 dari 3 dinding perlu tindakan.',
              style: sans(12, color: C.muted),
            ),
            const SizedBox(height: 16),
            _ScanPanel(
              onScan: () => _scan(context),
              onGallery: () => _scan(context),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(child: StatCell('12', 'PEMINDAIAN')),
                const SizedBox(width: 8),
                const Expanded(child: StatCell('38', 'AREA')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(child: StatCell('3', 'DINDING')),
                const SizedBox(width: 8),
                const Expanded(child: StatCell('2', 'PERLU TINDAKAN', alert: true)),
              ],
            ),
            const SizedBox(height: 22),
            SectionHead(
              title: 'Pemeriksaan terakhir',
              action: 'Lihat semua',
              onAction: () => _history(context),
            ),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: C.card,
                border: Border.all(color: C.line),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _ScanRow(
                    result: demoMain,
                    status: 'PERLU TINDAKAN',
                    alert: true,
                    onTap: () => _result(context, demoMain),
                  ),
                  const Divider(height: 1, color: C.lineSoft),
                  _ScanRow(
                    result: demoSecond,
                    status: 'PERLU TINDAKAN',
                    alert: true,
                    onTap: () => _result(context, demoSecond),
                  ),
                  const Divider(height: 1, color: C.lineSoft),
                  _ScanRow(
                    result: demoCorner,
                    status: 'DIPANTAU',
                    alert: false,
                    onTap: () => _result(context, demoCorner),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHead(title: 'Panduan singkat'),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: C.line),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < tips.length; i++) ...[
                    _GuideRow(tip: tips[i]),
                    if (i < tips.length - 1)
                      const Divider(height: 1, color: C.lineSoft),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Alat bantu pemeriksaan. Bukan diagnosis medis atau jaminan kondisi bangunan.',
              style: sans(10, color: C.muted, height: 1.5),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        index: 0,
        onHome: () {},
        onScan: () => _scan(context),
        onHistory: () => _history(context),
      ),
    );
  }
}

class _ScanPanel extends StatelessWidget {
  final VoidCallback onScan;
  final VoidCallback onGallery;

  const _ScanPanel({required this.onScan, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: C.card,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PEMINDAIAN BARU',
                      style: mono(8, w: FontWeight.w600, color: C.clay, ls: 1),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Periksa satu bidang dinding.',
                      style: sans(16, w: FontWeight.w600, height: 1.2, ls: -0.4),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Foto tegak lurus, jarak ± 1 m, cahaya cukup.',
                      style: sans(10.5, color: C.muted, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 84,
                height: 84,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/images/scan_main.jpg', fit: BoxFit.cover),
                      const CustomPaint(painter: _CornerPainter()),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ActionButton(
            label: 'Mulai pindai',
            icon: Icons.photo_camera_outlined,
            onTap: onScan,
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton.icon(
              onPressed: onGallery,
              icon: const Icon(Icons.image_outlined, size: 14, color: C.muted),
              label: Text('Galeri', style: mono(8.5, w: FontWeight.w500, color: C.muted)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = C.onPine.withValues(alpha: 0.9)
      ..strokeWidth = 1.4;
    const inset = 8.0;
    const len = 11.0;
    for (final c in [
      [Offset(inset, inset), const Offset(1, 1)],
      [Offset(size.width - inset, inset), const Offset(-1, 1)],
      [Offset(inset, size.height - inset), const Offset(1, -1)],
      [Offset(size.width - inset, size.height - inset), const Offset(-1, -1)],
    ]) {
      final o = c[0];
      final d = c[1];
      canvas.drawLine(o, Offset(o.dx + d.dx * len, o.dy), p);
      canvas.drawLine(o, Offset(o.dx, o.dy + d.dy * len), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanRow extends StatelessWidget {
  final ScanResult result;
  final String status;
  final bool alert;
  final VoidCallback onTap;

  const _ScanRow({
    required this.result,
    required this.status,
    required this.alert,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              height: 46,
              child: ScanPhoto(result: result, radius: 4, numbers: false),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDateShort(result.date).toUpperCase(),
                    style: mono(7.5, color: C.muted, ls: 0.5),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    result.headline,
                    style: sans(12, w: FontWeight.w600, ls: -0.2),
                  ),
                ],
              ),
            ),
            StatusChip(status, alert: alert),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 17, color: C.muted),
          ],
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final (String, String, String) tip;

  const _GuideRow({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tip.$1, style: mono(8.5, w: FontWeight.w600, color: C.pine)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.$2, style: sans(11.5, w: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(tip.$3, style: sans(10, color: C.muted, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
