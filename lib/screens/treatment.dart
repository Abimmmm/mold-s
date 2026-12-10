import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'home.dart';

class TreatmentScreen extends StatelessWidget {
  final bool standalone;

  const TreatmentScreen({super.key, this.standalone = false});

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
            PageHeader(
              title: 'Tindakan',
              onBack: () => _back(context),
            ),
            const SizedBox(height: 18),
            Text(
              'PANDUAN',
              style: sans(9, w: FontWeight.w600, color: C.muted, ls: 1.6),
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                style: sans(32, w: FontWeight.w600, height: 1.05, ls: -1.2),
                children: [
                  const TextSpan(text: 'Tiga langkah\nuntuk '),
                  TextSpan(text: 'dinding ini.', style: serif(36, height: 0.95)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Urutannya penting: bersihkan dulu, keringkan sumbernya, baru pantau hasilnya.',
              style: sans(12.5, color: C.muted, height: 1.55),
            ),
            const SizedBox(height: 26),
            const _Step(
              number: '01',
              title: 'Bersihkan',
              body:
                  'Gunakan larutan cuka 1:3 atau fungisida rumah tangga. Pakai sarung tangan dan masker, lalu lap hingga permukaan kering.',
            ),
            const _Step(
              number: '02',
              title: 'Keringkan sumbernya',
              body:
                  'Cari penyebab kelembapan: pipa bocor, ventilasi buruk, atau atap. Perbaiki dulu sebelum mengecat ulang.',
            ),
            const _Step(
              number: '03',
              title: 'Pantau',
              body:
                  'Foto ulang area yang sama setelah 7 hari. Bila bercak meluas atau muncul lagi, panggil ahli bangunan.',
              last: true,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: C.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Aplikasi ini alat bantu. Untuk area luas, berulang, atau di dekat instalasi listrik, gunakan jasa pemeriksa bangunan.',
                      style: sans(10.5, color: C.muted, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            PillButton(
              label: 'Kembali ke hasil',
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String title;
  final String body;
  final bool last;

  const _Step({
    required this.number,
    required this.title,
    required this.body,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: C.line),
          bottom: last
              ? const BorderSide(color: C.line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              number,
              style: sans(9.5, w: FontWeight.w600, color: C.muted, ls: 0.7),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: sans(15.5, w: FontWeight.w600, ls: -0.3)),
                const SizedBox(height: 5),
                Text(body, style: sans(11.5, color: C.muted, height: 1.55)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
