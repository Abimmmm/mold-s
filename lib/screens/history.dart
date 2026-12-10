import 'package:flutter/material.dart';

import '../data.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home.dart';
import 'result.dart';
import 'scan.dart';

class HistoryScreen extends StatefulWidget {
  final bool standalone;

  const HistoryScreen({super.key, this.standalone = false});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _filter = 0;

  void _back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  void _home(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _scan(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ValueListenableBuilder<List<ScanResult>>(
          valueListenable: historyStore,
          builder: (context, all, _) {
            final items = switch (_filter) {
              1 => all.where((e) => e.count > 0).toList(),
              2 => all.where((e) => e.count == 0).toList(),
              _ => all,
            };
            final withFindings = all.where((e) => e.count > 0).length;
            final clean = all.length - withFindings;

            return ListView(
              padding: const EdgeInsets.fromLTRB(22, 2, 22, 28),
              children: [
                PageHeader(
                  title: 'Riwayat',
                  onBack: () => _back(context),
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    style: sans(32, w: FontWeight.w600, height: 1.02, ls: -1.2),
                    children: [
                      const TextSpan(text: 'Riwayat\n'),
                      TextSpan(
                        text: 'pemeriksaan.',
                        style: serif(36, height: 0.95),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    ChipSmall(
                      label: 'Semua ${all.length}',
                      active: _filter == 0,
                      onTap: () => setState(() => _filter = 0),
                    ),
                    const SizedBox(width: 7),
                    ChipSmall(
                      label: 'Ada temuan $withFindings',
                      active: _filter == 1,
                      onTap: () => setState(() => _filter = 1),
                    ),
                    const SizedBox(width: 7),
                    ChipSmall(
                      label: 'Bersih $clean',
                      active: _filter == 2,
                      onTap: () => setState(() => _filter = 2),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Belum ada pemeriksaan pada filter ini.',
                      style: sans(12, color: C.muted),
                    ),
                  )
                else
                  for (final item in items) ...[
                    _HistoryCard(
                      result: item,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ResultScreen(result: item),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                const SizedBox(height: 8),
                Text(
                  'Riwayat pada prototipe ini disimpan selama aplikasi berjalan.',
                  style: sans(10, color: C.muted, height: 1.5),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MoldBottomNav(
        index: 2,
        onHome: () => _home(context),
        onScan: () => _scan(context),
        onHistory: () {},
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ScanResult result;
  final VoidCallback onTap;

  const _HistoryCard({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: C.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: ScanPhoto(result: result, radius: 10, numbers: false),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DINDING · ${formatDate(result.date)}',
                      style: sans(8, w: FontWeight.w600, color: C.muted, ls: 1.1),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      result.headline,
                      style: sans(13.5, w: FontWeight.w600, ls: -0.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(result.confidence * 100).round()}% keyakinan  ·  ${pct(result.areaPct)}% luas',
                      style: sans(10, color: C.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 16, color: C.muted),
            ],
          ),
        ),
      ),
    );
  }
}
