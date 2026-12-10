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
          ColoredBox(color: Colors.black.withValues(alpha: 0.18)),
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
                          top: (box.maxHeight - 120) * _c.value,
                          child: Container(
                            height: 1.5,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 4),
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close_rounded),
                  color: C.onDark,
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
                22,
                22,
                22,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: C.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'MENGANALISIS',
                    style: sans(9, w: FontWeight.w600, color: C.muted, ls: 1.7),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Mencari area jamur…',
                    style: sans(22, w: FontWeight.w600, ls: -0.7),
                  ),
                  const SizedBox(height: 18),
                  AnimatedBuilder(
                    animation: _c,
                    builder: (context, _) {
                      return Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Container(
                              height: 2.5,
                              color: C.line,
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: _c.value.clamp(0.02, 1),
                                child: Container(color: C.ink),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                '${(_c.value * 100).round()}%',
                                style: sans(10, w: FontWeight.w600, color: C.muted),
                              ),
                              const Spacer(),
                              Text(
                                'YOLOv8s · 640 px',
                                style: sans(10, color: C.muted),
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
