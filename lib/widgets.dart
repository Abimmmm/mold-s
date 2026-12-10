import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

class AppHeader extends StatelessWidget {
  final String? title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool dark;
  final bool brand;

  const AppHeader({
    super.key,
    this.title,
    this.onBack,
    this.actions = const [],
    this.dark = false,
    this.brand = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.onPine : C.ink;
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, size: 19),
              color: fg,
              tooltip: 'Kembali',
            )
          else
            const SizedBox(width: 2),
          if (brand) const BrandMark(),
          if (brand && title != null) const SizedBox(width: 12),
          if (title != null)
            Expanded(
              child: Text(
                title!,
                style: sans(13, w: FontWeight.w600, color: fg, ls: -0.1),
              ),
            )
          else
            const Spacer(),
          ...actions,
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  final bool dark;
  const BrandMark({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final fg = dark ? C.onPine : C.pine;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(border: Border.all(color: fg, width: 1.5)),
          child: Center(
            child: Container(width: 5, height: 5, color: fg),
          ),
        ),
        const SizedBox(width: 8),
        Text('MOLD-S', style: sans(11.5, w: FontWeight.w700, color: fg, ls: 2.6)),
      ],
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final bool filled;

  const Tag(this.text, {super.key, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? C.ink : C.card,
        border: Border.all(color: filled ? C.ink : C.line),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: mono(
          7.5,
          w: FontWeight.w600,
          color: filled ? C.onPine : C.muted,
          ls: 0.9,
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String text;
  final bool alert;
  final bool empty;

  const StatusChip(this.text, {super.key, this.alert = false, this.empty = false});

  @override
  Widget build(BuildContext context) {
    final tone = empty ? C.muted : (alert ? C.clay : C.pine);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.08),
        border: Border.all(color: tone.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: mono(7.5, w: FontWeight.w600, color: tone, ls: 0.8),
      ),
    );
  }
}

class SectionHead extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHead({
    super.key,
    required this.title,
    this.action,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: sans(16, w: FontWeight.w600, ls: -0.3)),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                action!.toUpperCase(),
                style: mono(8, w: FontWeight.w600, color: C.pine, ls: 0.7),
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
    this.radius = 12,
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
          CustomPaint(painter: BoxesPainter(result.areas, numbers: numbers)),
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
          ..strokeWidth = 4.5
          ..color = C.card.withValues(alpha: 0.75),
      );
      canvas.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = C.clay,
      );

      if (!numbers) continue;
      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            fontFamily: 'PlexMono',
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            color: C.onPine,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width + 12;
      final top = r.top - 17 < 0 ? r.top : r.top - 17;
      final tag = Rect.fromLTWH(r.left, top, w, 15);
      canvas.drawRect(tag, Paint()..color = C.clay);
      tp.paint(canvas, Offset(tag.left + 6, tag.top + 3));
    }
  }

  @override
  bool shouldRepaint(covariant BoxesPainter old) =>
      old.areas != areas || old.numbers != numbers;
}

class Meter extends StatelessWidget {
  final double value;
  final String label;
  final bool alert;

  const Meter({
    super.key,
    required this.value,
    this.label = 'KEYAKINAN',
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = alert ? C.clay : C.pine;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: mono(8, w: FontWeight.w600, color: C.muted, ls: 1)),
            const Spacer(),
            Text(
              '${(value * 100).round()}%',
              style: mono(10, w: FontWeight.w600, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Container(
            height: 5,
            color: C.lineSoft,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.02, 1),
              child: Container(color: color),
            ),
          ),
        ),
      ],
    );
  }
}

class ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final IconData? icon;

  const ActionButton({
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
      height: 50,
      child: Material(
        color: filled ? C.pine : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: filled ? null : Border.all(color: C.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: filled ? C.onPine : C.ink),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: sans(
                    13,
                    w: FontWeight.w600,
                    color: filled ? C.onPine : C.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final int index;
  final VoidCallback onHome;
  final VoidCallback onScan;
  final VoidCallback onHistory;

  const BottomNav({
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
          height: 62,
          child: Row(
            children: [
              Expanded(
                child: _tab(
                  icon: Icons.space_dashboard_outlined,
                  label: 'Ringkasan',
                  active: index == 0,
                  onTap: onHome,
                ),
              ),
              Expanded(
                child: _tab(
                  icon: Icons.photo_camera_outlined,
                  label: 'Pindai',
                  active: index == 1,
                  onTap: onScan,
                ),
              ),
              Expanded(
                child: _tab(
                  icon: Icons.description_outlined,
                  label: 'Laporan',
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

  Widget _tab({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final color = active ? C.pine : C.muted;
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: active ? C.pine : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: sans(8.5, w: active ? FontWeight.w600 : FontWeight.w500, color: color),
            ),
          ],
        ),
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? C.pine : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: active ? C.pine : C.line),
        ),
        child: Text(
          label,
          style: mono(
            8.5,
            w: FontWeight.w500,
            color: active ? C.onPine : C.muted,
          ),
        ),
      ),
    );
  }
}

class StatCell extends StatelessWidget {
  final String value;
  final String label;
  final bool alert;

  const StatCell(this.value, this.label, {super.key, this.alert = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      decoration: BoxDecoration(
        color: C.card,
        border: Border.all(color: C.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: sans(21, w: FontWeight.w600, ls: -0.6, color: alert ? C.clay : C.ink),
          ),
          const SizedBox(height: 2),
          Text(label, style: mono(7.5, color: C.muted, ls: 0.4)),
        ],
      ),
    );
  }
}

class Rule extends StatelessWidget {
  final Color color;
  const Rule({super.key, this.color = C.line});

  @override
  Widget build(BuildContext context) => Container(height: 1, color: color);
}
