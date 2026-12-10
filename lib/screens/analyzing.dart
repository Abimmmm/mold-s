import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../analysis.dart';
import '../data.dart';
import '../theme.dart';
import 'result.dart';

class AnalyzingScreen extends StatefulWidget {
  final Uint8List? bytes;
  final bool standalone;

  const AnalyzingScreen({
    super.key,
    this.bytes,
    this.standalone = false,
  });

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.standalone) {
      _c.value = 0.62;
    } else {
      _c.addStatusListener((s) {
        if (s == AnimationStatus.completed) _finish();
      });
      _c.forward();
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    final result = widget.bytes == null
        ? demoMain
        : await Analyzer.analyze(widget.bytes!);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.bytes != null
        ? Image.memory(widget.bytes!, fit: BoxFit.cover)
        : Image.asset('assets/images/scan_main.jpg', fit: BoxFit.cover);

    return Scaffold(
      backgroundColor: C.dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          image,
          ColoredBox(color: Colors.black.withValues(alpha: 0.2)),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, box) {
                return AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    return Stack(
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: (box.maxHeight - 150) * _c.value,
                          child: Container(
                            height: 1.2,
                            color: C.onPine.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 6, top: 2),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                  color: C.onPine,
                  tooltip: 'Batal',
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                18,
                16,
                18,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: C.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                border: Border(top: BorderSide(color: C.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Steps(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'MEMPROSES',
                        style: mono(8, w: FontWeight.w600, color: C.clay, ls: 1),
                      ),
                      const Spacer(),
                      Text(
                        'YOLOv8s · 640 px',
                        style: mono(7.5, color: C.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Mencari area jamur…',
                    style: sans(20, w: FontWeight.w600, ls: -0.7),
                  ),
                  const SizedBox(height: 14),
                  AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      return Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Container(
                              height: 5,
                              color: C.lineSoft,
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: _c.value.clamp(0.02, 1),
                                child: Container(color: C.pine),
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Text(
                                '${(_c.value * 100).round()}%',
                                style: mono(8.5, w: FontWeight.w600, color: C.pine),
                              ),
                              const Spacer(),
                              Text(
                                '≈ 0,4 s',
                                style: mono(8, color: C.muted),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const labels = ['AMBIL', 'ANALISIS', 'LAPORAN'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == labels.length - 1 ? 0 : 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 2,
                    color: i <= 1 ? C.pine : C.line,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '0${i + 1} ${labels[i]}',
                    style: mono(
                      6.8,
                      w: FontWeight.w500,
                      color: i <= 1 ? C.pine : C.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
