import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme.dart';
import '../widgets.dart';
import 'analyzing.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _busy = false;

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1280,
      );
    } catch (_) {
      file = null;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final bytes = file == null ? null : await file.readAsBytes();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AnalyzingScreen(bytes: bytes)),
    );
  }

  void _demo() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AnalyzingScreen(bytes: null)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.dark,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: 'Pindai dinding',
              onBack: () => Navigator.of(context).pop(),
              dark: true,
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.bolt_outlined, size: 19),
                  color: C.onPine,
                  tooltip: 'Flash',
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/images/scan_main.jpg', fit: BoxFit.cover),
                      ColoredBox(color: Colors.black.withValues(alpha: 0.24)),
                      const CustomPaint(painter: _MeasurePainter()),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 14,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: C.dark.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              'TEGAK LURUS · JARAK ± 1 M',
                              style: mono(7.5, w: FontWeight.w500, color: C.onPine, ls: 0.7),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: C.bg,
                border: Border(top: BorderSide(color: C.line)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            'PRATINJAU KAMERA',
                            style: mono(7.5, w: FontWeight.w600, color: C.muted, ls: 0.8),
                          ),
                          const Spacer(),
                          Text('1×', style: mono(8, color: C.muted)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Posisikan dinding di dalam bingkai.',
                          style: sans(11, color: C.muted),
                        ),
                      ),
                      const SizedBox(height: 11),
                      Row(
                        children: [
                          _RoundAction(
                            icon: Icons.image_outlined,
                            onTap: () => _pick(ImageSource.gallery),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: ActionButton(
                              label: _busy ? 'Membuka…' : 'Ambil foto',
                              icon: Icons.photo_camera_outlined,
                              onTap: _busy ? null : () => _pick(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: 9),
                          _RoundAction(
                            icon: Icons.flip_camera_android_outlined,
                            onTap: () {},
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _demo,
                        child: Text(
                          'Gunakan contoh foto',
                          style: mono(8.5, w: FontWeight.w500, color: C.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 50,
        decoration: BoxDecoration(
          border: Border.all(color: C.line),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 19, color: C.ink),
      ),
    );
  }
}

class _MeasurePainter extends CustomPainter {
  const _MeasurePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final corner = Paint()
      ..color = C.onPine.withValues(alpha: 0.9)
      ..strokeWidth = 1.6;
    const inset = 18.0;
    const len = 24.0;
    for (final c in [
      [Offset(inset, inset), const Offset(1, 1)],
      [Offset(size.width - inset, inset), const Offset(-1, 1)],
      [Offset(inset, size.height - inset), const Offset(1, -1)],
      [Offset(size.width - inset, size.height - inset), const Offset(-1, -1)],
    ]) {
      final o = c[0];
      final d = c[1];
      canvas.drawLine(o, Offset(o.dx + d.dx * len, o.dy), corner);
      canvas.drawLine(o, Offset(o.dx, o.dy + d.dy * len), corner);
    }

    final tick = Paint()
      ..color = C.onPine.withValues(alpha: 0.32)
      ..strokeWidth = 1;
    for (var y = 56.0; y < size.height - 56; y += 26) {
      canvas.drawLine(Offset(18, y), Offset(24, y), tick);
      canvas.drawLine(
        Offset(size.width - 18, y),
        Offset(size.width - 24, y),
        tick,
      );
    }

    final center = Paint()
      ..color = C.onPine.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    final cy = size.height / 2;
    canvas.drawLine(Offset(size.width / 2 - 11, cy), Offset(size.width / 2 - 4, cy), center);
    canvas.drawLine(Offset(size.width / 2 + 4, cy), Offset(size.width / 2 + 11, cy), center);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
