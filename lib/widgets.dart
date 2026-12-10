import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

class PageHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool dark;

  const PageHeader({
    super.key,
    this.title,
    this.onBack,
    this.actions = const [],
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.onDark : C.ink;
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              color: fg,
              tooltip: 'Kembali',
            )
          else
            const SizedBox(width: 10),
          Expanded(
            child: Text(
              title ?? '',
              style: sans(13, w: FontWeight.w600, color: fg, ls: -0.1),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...actions,
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class LogoMark extends StatelessWidget {
  final bool dark;
  const LogoMark({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.onDark : C.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 5, height: 16, color: fg),
        const SizedBox(width: 8),
        Text(
          'MOLD-S',
          style: sans(13, w: FontWeight.w700, color: fg, ls: 2.2),
        ),
      ],
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const Tag(this.text, {super.key, this.bg = C.ink, this.fg = C.onDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: bg,
      child: Text(text, style: sans(8.5, w: FontWeight.w600, color: fg, ls: 1.3)),
    );
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? accent;
  final String? action;
  final VoidCallback? onAction;

  const SectionHead({
    super.key,
    required this.title,
    this.accent,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(title, style: sans(18, w: FontWeight.w600, ls: -0.4)),
        if (accent != null) ...[
          const SizedBox(width: 5),
          Text(accent!, style: serif(21, height: 0.9)),
        ],
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Text(action!, style: sans(11, w: FontWeight.w500, color: C.muted)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 12, color: C.muted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ScanPhoto extends StatelessWidget {
  final ScanResult result;
  final double radius;
  final bool numbers;
  final BoxFit fit;

  const ScanPhoto({
    super.key,
    required this.result,
    this.radius = 18,
    this.numbers = true,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final image = result.bytes != null
        ? Image.memory(result.bytes!, fit: fit, gaplessPlayback: true)
        : Image.asset(result.asset!, fit: fit);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          image,
          CustomPaint(
            painter: BoxesPainter(result.areas, numbers: numbers),
          ),
        ],
      ),
    );
  }
}

class BoxesPainter extends CustomPainter {
  final List<Area> areas;
  final bool numbers;

  const BoxesPainter(this.areas, {this.numbers = true});

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < areas.length; i++) {
      final a = areas[i];
      final r = Rect.fromLTWH(
        a.box.left * size.width,
        a.box.top * size.height,
        a.box.width * size.width,
        a.box.height * size.height,
      );
      canvas.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = Colors.black.withValues(alpha: 0.28),
      );
      canvas.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );

      if (!numbers) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width + 13;
      final top = r.top - 19 < 0 ? r.top : r.top - 19;
      final tag = Rect.fromLTWH(r.left, top, w, 17);
      canvas.drawRect(tag, Paint()..color = C.ink);
      tp.paint(canvas, Offset(tag.left + 6, tag.top + 3.5));
    }
  }

  @override
  bool shouldRepaint(covariant BoxesPainter old) =>
      old.areas != areas || old.numbers != numbers;
}

class ConfidenceRing extends StatelessWidget {
  final double value;
  final double size;

  const ConfidenceRing({super.key, required this.value, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(value),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${(value * 100).round()}%', style: sans(18, w: FontWeight.w600, ls: -0.6)),
              const SizedBox(height: 1),
              Text(
                'KEYAKINAN',
                style: sans(6.8, w: FontWeight.w600, color: C.muted, ls: 1.1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = C.line;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..color = C.ink;
    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}

class HeroButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  const HeroButton({
    super.key,
    required this.label,
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? C.onDark : Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: filled ? Colors.transparent : Colors.white.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: filled ? C.ink : C.onDark),
              const SizedBox(width: 7),
              Text(
                label,
                style: sans(11.5, w: FontWeight.w600, color: filled ? C.ink : C.onDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final IconData? icon;

  const PillButton({
    super.key,
    required this.label,
    this.onTap,
    this.filled = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: Material(
        color: filled ? C.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              border: filled ? null : Border.all(color: C.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: sans(13.5, w: FontWeight.w600, color: filled ? C.onDark : C.ink),
                ),
                if (icon != null) ...[
                  const SizedBox(width: 8),
                  Icon(icon, size: 15, color: filled ? C.onDark : C.ink),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MoldBottomNav extends StatelessWidget {
  final int index;
  final VoidCallback onHome;
  final VoidCallback onScan;
  final VoidCallback onHistory;

  const MoldBottomNav({
    super.key,
    required this.index,
    required this.onHome,
    required this.onScan,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: C.bg,
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              Expanded(
                child: _item(
                  icon: Icons.grid_view_outlined,
                  label: 'Beranda',
                  active: index == 0,
                  onTap: onHome,
                ),
              ),
              SizedBox(
                width: 92,
                child: Center(
                  child: GestureDetector(
                    onTap: onScan,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: C.ink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_camera_outlined,
                        color: C.onDark,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _item(
                  icon: Icons.history_rounded,
                  label: 'Riwayat',
                  active: index == 2,
                  onTap: onHistory,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final color = active ? C.ink : C.muted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(label, style: sans(9, w: FontWeight.w500, color: color, ls: 0.2)),
        ],
      ),
    );
  }
}

class ChipSmall extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const ChipSmall({
    super.key,
    required this.label,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? C.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: active ? C.ink : C.line),
        ),
        child: Text(
          label,
          style: sans(10.5, w: FontWeight.w500, color: active ? C.onDark : C.muted),
        ),
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  final Color color;
  const Hairline({super.key, this.color = C.line});

  @override
  Widget build(BuildContext context) => Container(height: 1, color: color);
}
