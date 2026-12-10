import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'about.dart';
import 'history.dart';
import 'result.dart';
import 'scan.dart';

const _grayscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _scan(BuildContext c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => const ScanScreen()),
      );

  void _history(BuildContext c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => const HistoryScreen()),
      );

  void _result(BuildContext c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => ResultScreen(result: demoMain)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
          children: [
            Row(
              children: [
                const LogoMark(),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: C.line),
                    ),
                    child: Text('A', style: sans(12, w: FontWeight.w600)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              'ABIM  ·  10 DES 2026',
              style: sans(9.5, w: FontWeight.w600, color: C.muted, ls: 1.4),
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                style: sans(35, w: FontWeight.w600, height: 1.03, ls: -1.5),
                children: [
                  const TextSpan(text: 'Siap memeriksa\n'),
                  TextSpan(text: 'dinding', style: serif(39, height: 0.92)),
                  const TextSpan(text: ' hari ini?'),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _HeroCard(onScan: () => _scan(context), onGallery: () => _scan(context)),
            const SizedBox(height: 30),
            SectionHead(
              title: 'Lembar',
              accent: 'saya',
              action: 'Lihat semua',
              onAction: () => _history(context),
            ),
            const SizedBox(height: 12),
            const _StatsRow(),
            const SizedBox(height: 28),
            SectionHead(
              title: 'Pemeriksaan',
              accent: 'terakhir',
              action: 'Buka',
              onAction: () => _result(context),
            ),
            const SizedBox(height: 12),
            _LastScanCard(onTap: () => _result(context)),
            const SizedBox(height: 30),
            SectionHead(title: 'Cara', accent: 'memindai'),
            const SizedBox(height: 4),
            for (final tip in tips) _TipRow(tip: tip),
            const SizedBox(height: 18),
            Text(
              'Alat bantu pemeriksaan. Bukan diagnosis medis atau jaminan kondisi bangunan.',
              style: sans(10.5, color: C.muted, height: 1.5),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MoldBottomNav(
        index: 0,
        onHome: () {},
        onScan: () => _scan(context),
        onHistory: () => _history(context),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onScan;
  final VoidCallback onGallery;

  const _HeroCard({required this.onScan, required this.onGallery});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 336,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: _grayscale,
              child: Image.asset('assets/images/hero.jpg', fit: BoxFit.cover),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.72),
                  ],
                  stops: const [0.35, 1],
                ),
              ),
            ),
            Positioned(
              left: 14,
              top: 14,
              child: Tag(
                'CONTOH PEMINDAIAN',
                bg: Colors.black.withValues(alpha: 0.55),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PEMINDAIAN CEPAT',
                    style: sans(8.5, w: FontWeight.w600, color: Colors.white70, ls: 1.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Temukan jamur\nsebelum menyebar',
                    style: sans(24, w: FontWeight.w600, color: C.onDark, height: 1.08, ls: -0.7),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      HeroButton(
                        label: 'Kamera',
                        icon: Icons.photo_camera_outlined,
                        filled: true,
                        onTap: onScan,
                      ),
                      const SizedBox(width: 9),
                      HeroButton(
                        label: 'Galeri',
                        icon: Icons.image_outlined,
                        onTap: onGallery,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          const Expanded(child: _Stat('12', 'Pemindaian')),
          Container(width: 1, color: C.line),
          const Expanded(child: _Stat('38', 'Area')),
          Container(width: 1, color: C.line),
          const Expanded(child: _Stat('3', 'Dinding')),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: sans(25, w: FontWeight.w600, ls: -0.8)),
        const SizedBox(height: 3),
        Text(label, style: sans(9.5, color: C.muted, ls: 0.2)),
      ],
    );
  }
}

class _LastScanCard extends StatelessWidget {
  final VoidCallback onTap;
  const _LastScanCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                height: 84,
                child: ScanPhoto(result: demoMain, radius: 10, numbers: false),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DINDING · ${formatDate(demoMain.date)}',
                      style: sans(8.5, w: FontWeight.w600, color: C.muted, ls: 1.1),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      demoMain.headline,
                      style: sans(14.5, w: FontWeight.w600, ls: -0.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keyakinan ${(demoMain.confidence * 100).round()}%  ·  ${demoMain.ms} ms',
                      style: sans(10.5, color: C.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 17, color: C.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  final (String, String, String) tip;
  const _TipRow({required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30,
            child: Text(
              tip.$1,
              style: sans(9.5, w: FontWeight.w600, color: C.muted, ls: 0.8),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip.$2, style: sans(13, w: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  tip.$3,
                  style: sans(11.5, color: C.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
