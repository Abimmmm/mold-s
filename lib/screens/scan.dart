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
            PageHeader(
              title: 'Pindai dinding',
              onBack: () => Navigator.of(context).pop(),
              dark: true,
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.bolt_outlined, size: 20),
                  color: C.onDark,
                  tooltip: 'Flash',
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/scan_main.jpg',
                        fit: BoxFit.cover,
                      ),
                      ColoredBox(color: Colors.black.withValues(alpha: 0.26)),
                      const CustomPaint(painter: _FramePainter()),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 16,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.42),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              'Tegak lurus  ·  jarak ± 1 m',
                              style: sans(10.5, color: C.onDark),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
              child: Column(
                children: [
                  Text(
                    'Pastikan cahaya cukup dan tidak ada bayangan tajam.',
                    style: sans(11, color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _CircleAction(
                        icon: Icons.image_outlined,
                        label: 'Galeri',
                        onTap: () => _pick(ImageSource.gallery),
                      ),
                      GestureDetector(
                        onTap: () => _pick(ImageSource.camera),
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          padding: const EdgeInsets.all(7),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      _CircleAction(
                        icon: Icons.flip_camera_android_outlined,
                        label: 'Balik',
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: _demo,
                    child: Text(
                      'Gunakan contoh foto',
                      style: sans(11, w: FontWeight.w500, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CircleAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Icon(icon, size: 19, color: C.onDark),
          ),
        ),
        const SizedBox(height: 5),
        Text(label, style: sans(8.5, color: Colors.white60)),
      ],
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    const inset = 26.0;
    const len = 28.0;
    final corners = [
      [Offset(inset, inset), const Offset(1, 1)],
      [Offset(size.width - inset, inset), const Offset(-1, 1)],
      [Offset(inset, size.height - inset), const Offset(1, -1)],
      [Offset(size.width - inset, size.height - inset), const Offset(-1, -1)],
    ];
    for (final c in corners) {
      final o = c[0];
      final dir = c[1];
      canvas.drawLine(o, Offset(o.dx + dir.dx * len, o.dy), p);
      canvas.drawLine(o, Offset(o.dx, o.dy + dir.dy * len), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
