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
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
          children: [
            AppHeader(title: 'Tindakan', onBack: () => _back(context)),
            const SizedBox(height: 16),
            Text(
              'PROTOKOL · 03 LANGKAH',
              style: mono(8, w: FontWeight.w600, color: C.clay, ls: 1),
            ),
            const SizedBox(height: 8),
            Text(
              'Tangani area ini.',
              style: sans(27, w: FontWeight.w600, ls: -1),
            ),
            const SizedBox(height: 7),
            Text(
              'Urutannya penting: bersihkan dulu, keringkan sumbernya, baru pantau hasilnya.',
              style: sans(11.5, color: C.muted, height: 1.55),
            ),
            const SizedBox(height: 22),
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
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: C.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, size: 15, color: C.clay),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Aplikasi ini alat bantu. Untuk area luas, berulang, atau di dekat instalasi listrik, gunakan jasa pemeriksa bangunan.',
                      style: sans(10, color: C.muted, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ActionButton(
              label: 'Tandai sudah dipantau',
              icon: Icons.check_rounded,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ditandai untuk pemantauan 7 hari')),
                );
              },
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(
                  'Kembali ke laporan',
                  style: mono(9.5, w: FontWeight.w500, color: C.muted),
                ),
              ),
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
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: C.pine, width: 1.2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text(
                    number,
                    style: mono(7.5, w: FontWeight.w600, color: C.pine),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: 1, color: C.line),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: sans(14, w: FontWeight.w600, ls: -0.3)),
                  const SizedBox(height: 4),
                  Text(body, style: sans(10.5, color: C.muted, height: 1.55)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
