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
            final findings = all.where((e) => e.count > 0).length;
            final clean = all.length - findings;

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 24),
              children: [
                AppHeader(title: 'Laporan', onBack: () => _back(context)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text('Berkas', style: sans(26, w: FontWeight.w600, ls: -0.9)),
                    const Spacer(),
                    Text(
                      '${all.length} BERKAS',
                      style: mono(8.5, w: FontWeight.w500, color: C.muted, ls: 0.7),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChipSmall(
                      label: 'Semua ${all.length}',
                      active: _filter == 0,
                      onTap: () => setState(() => _filter = 0),
                    ),
                    const SizedBox(width: 6),
                    ChipSmall(
                      label: 'Temuan $findings',
                      active: _filter == 1,
                      onTap: () => setState(() => _filter = 1),
                    ),
                    const SizedBox(width: 6),
                    ChipSmall(
                      label: 'Bersih $clean',
                      active: _filter == 2,
                      onTap: () => setState(() => _filter = 2),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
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
                            Expanded(child: Text('TANGGAL', style: mono(7.5, w: FontWeight.w600))),
                            SizedBox(
                              width: 42,
                              child: Text(
                                'AREA',
                                textAlign: TextAlign.center,
                                style: mono(7.5, w: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 86,
                              child: Text(
                                'STATUS',
                                textAlign: TextAlign.right,
                                style: mono(7.5, w: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 18),
                          ],
                        ),
                      ),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Text(
                            'Belum ada laporan pada filter ini.',
                            style: sans(11.5, color: C.muted),
                          ),
                        )
                      else
                        for (var i = 0; i < items.length; i++) ...[
                          _ReportRow(
                            result: items[i],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ResultScreen(result: items[i]),
                              ),
                            ),
                          ),
                          if (i < items.length - 1)
                            const Divider(height: 1, color: C.lineSoft),
                        ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Prototipe: laporan disimpan selama aplikasi berjalan.',
                  style: sans(9.5, color: C.muted, height: 1.45),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNav(
        index: 2,
        onHome: () => _home(context),
        onScan: () => _scan(context),
        onHistory: () {},
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final ScanResult result;
  final VoidCallback onTap;

  const _ReportRow({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final alert = result.count > 0;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
        child: Row(
          children: [
            SizedBox(
              width: 38,
              height: 38,
              child: ScanPhoto(result: result, radius: 3, numbers: false),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(result.date),
                    style: mono(7.5, w: FontWeight.w500, color: C.muted, ls: 0.4),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    result.headline,
                    style: sans(11, w: FontWeight.w600, ls: -0.1),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 42,
              child: Text(
                '${result.count}',
                textAlign: TextAlign.center,
                style: mono(11, w: FontWeight.w600, color: alert ? C.clay : C.muted),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 86,
              child: Align(
                alignment: Alignment.centerRight,
                child: StatusChip(
                  alert ? 'PERIKSA' : 'BERSIH',
                  alert: alert,
                  empty: !alert,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, size: 16, color: C.muted),
          ],
        ),
      ),
    );
  }
}
