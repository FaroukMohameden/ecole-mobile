import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

// ───────────────────────── Marque ─────────────────────────

/// Pictogramme Elmedrassa « Aube » : livre ouvert, soleil doré et arc doré.
/// Même tracé que tool/make_icons.py (grille de 100 unités).
class BrandMark extends StatelessWidget {
  final double size;
  final Color color;
  const BrandMark({super.key, this.size = 40, this.color = Colors.white});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size * 1.0, size * 0.97), painter: _MarkPainter(color));
}

class _MarkPainter extends CustomPainter {
  final Color color;
  _MarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // zone utile : x 18.3..81.7, y 18.2..80  → 63.4 x 61.8
    final s = math.min(size.width / 63.4, size.height / 61.8);
    canvas.save();
    canvas.translate((size.width - 63.4 * s) / 2 - 18.3 * s, (size.height - 61.8 * s) / 2 - 18.2 * s);
    canvas.scale(s);

    final gold = Paint()
      ..shader = Em.goldGradient.createShader(const Rect.fromLTRB(22, 19, 78, 48));
    canvas.drawArc(
        Rect.fromCircle(center: const Offset(50, 47), radius: 28),
        math.pi,
        math.pi,
        false,
        gold
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.6);
    canvas.drawCircle(const Offset(50, 38), 10, gold..style = PaintingStyle.fill);

    final left = Path()
      ..moveTo(49.3, 80)
      ..cubicTo(40.3, 71, 28.3, 70, 18.3, 74)
      ..lineTo(18.3, 48)
      ..cubicTo(28.3, 44, 40.3, 45, 49.3, 54)
      ..close();
    final right = Path()
      ..moveTo(50.7, 80)
      ..cubicTo(59.7, 71, 71.7, 70, 81.7, 74)
      ..lineTo(81.7, 48)
      ..cubicTo(71.7, 44, 59.7, 45, 50.7, 54)
      ..close();
    final fill = Paint()..color = color;
    canvas.drawPath(left, fill);
    canvas.drawPath(right, fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter old) => old.color != color;
}

/// Motif d'étoiles à 8 branches, très discret, pour les fonds verts.
class StarPatternPainter extends CustomPainter {
  final double alpha;
  final Offset anchor; // en fraction de la taille
  StarPatternPainter({this.alpha = .07, this.anchor = const Offset(.9, .1)});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width * anchor.dx, size.height * anchor.dy);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (final r in [60.0, 110.0, 170.0, 240.0]) {
      for (final rot in [0.0, math.pi / 4]) {
        final path = Path();
        for (var i = 0; i < 4; i++) {
          final a = rot + i * math.pi / 2;
          final pt = c + Offset(math.cos(a), math.sin(a)) * r;
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        path.close();
        canvas.drawPath(path, paint);
      }
      canvas.drawCircle(c, r * 1.02, paint);
    }
  }

  @override
  bool shouldRepaint(covariant StarPatternPainter old) => false;
}

/// En-tête vert dégradé avec motif, coins bas arrondis.
class HeroHeader extends StatelessWidget {
  final Widget child;
  final double radius;
  final Offset anchor;
  const HeroHeader({super.key, required this.child, this.radius = 30, this.anchor = const Offset(.92, .05)});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: Em.heroGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
          boxShadow: Em.shadow(.18),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
          child: CustomPaint(
            painter: StarPatternPainter(anchor: anchor),
            child: SafeArea(bottom: false, child: child),
          ),
        ),
      );
}

/// AppBar des sous-pages : dégradé vert, retour automatique.
PreferredSizeWidget gradAppBar(String title, {List<Widget>? actions}) => AppBar(
      title: Text(title),
      actions: actions,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: Em.heroGradient,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        ),
      ),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(22))),
    );

// ───────────────────────── Petits éléments ─────────────────────────

final _arabicRe = RegExp(r'[؀-ۿ]');

/// Sens d'écriture selon le contenu (texte français dans une interface arabe, et inversement).
TextDirection textDir(String s) => _arabicRe.hasMatch(s) ? TextDirection.rtl : TextDirection.ltr;

class BidiText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const BidiText(this.text, {super.key, this.style});
  @override
  Widget build(BuildContext context) =>
      Text(text, style: style, textDirection: textDir(text), textAlign: TextAlign.start);
}


String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts[0].characters.first;
  return parts[0].characters.first + parts[1].characters.first;
}

class Avatar extends StatelessWidget {
  final String name;
  final double size;
  final bool ring;
  final Color? bg;
  const Avatar(this.name, {super.key, this.size = 48, this.ring = false, this.bg});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: bg == null ? Em.goldGradient : null,
          color: bg,
          border: ring ? Border.all(color: Colors.white.withValues(alpha: .9), width: 2.5) : null,
          boxShadow: ring ? Em.shadow(.25) : null,
        ),
        child: Text(initials(name),
            style: TextStyle(fontSize: size * .36, fontWeight: FontWeight.w800, color: Em.deep, height: 1)),
      );
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? accent; // liseré latéral
  final Gradient? gradient;
  final EdgeInsetsGeometry margin;
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color,
    this.accent,
    this.gradient,
    this.margin = const EdgeInsets.symmetric(vertical: 5),
  });
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Padding(
      padding: margin,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: gradient == null ? (color ?? Colors.white) : null,
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(color: gradient == null ? Em.line : Colors.transparent),
            boxShadow: Em.shadow(.04),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ClipRRect(
              borderRadius: radius,
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (accent != null) Container(width: 5, color: accent),
                  Expanded(child: Padding(padding: padding, child: child)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color? bg;
  final IconData? icon;
  final bool onDark;
  const Pill(this.text, {super.key, this.color = Em.primary, this.bg, this.icon, this.onDark = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: onDark ? Colors.white.withValues(alpha: .16) : (bg ?? color.withValues(alpha: .12)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 14, color: onDark ? Colors.white : color), const SizedBox(width: 4)],
          Flexible(
            child: Text(text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700, color: onDark ? Colors.white : color, height: 1.2)),
          ),
        ]),
      );
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const IconBadge(this.icon, {super.key, this.color = Em.primary, this.size = 44});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(size * .32)),
        child: Icon(icon, color: color, size: size * .52),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: Row(children: [
          Container(
              width: 4, height: 16, decoration: BoxDecoration(gradient: Em.goldGradient, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Em.ink))),
          if (trailing != null) trailing!,
        ]),
      );
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Object? value;
  final Color color;
  final String? hint;
  const StatTile({super.key, required this.icon, required this.label, required this.value, this.color = Em.primary, this.hint});
  @override
  Widget build(BuildContext context) => SoftCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconBadge(icon, color: color, size: 38),
          const SizedBox(height: 10),
          Text('${value ?? '-'}',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color, height: 1)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 13, color: Em.ink2, fontWeight: FontWeight.w500)),
          if (hint != null) Text(hint!, style: const TextStyle(fontSize: 11, color: Em.ink3)),
        ]),
      );
}

// ───────────────────────── États ─────────────────────────

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyView({super.key, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(color: Em.primary50, shape: BoxShape.circle),
              child: Icon(icon, size: 42, color: Em.light),
            ),
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Em.ink3, fontWeight: FontWeight.w500)),
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  final String text;
  final String retry;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.text, required this.retry, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(color: Em.danger50, shape: BoxShape.circle),
              child: const Icon(Icons.cloud_off_rounded, size: 40, color: Em.danger),
            ),
            const SizedBox(height: 14),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: Em.ink2)),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(160, 46)),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(retry),
            ),
          ]),
        ),
      );
}

/// Squelette animé pendant le chargement.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key});
  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final col = Color.lerp(const Color(0xFFE6ECE9), const Color(0xFFF3F6F4), _c.value)!;
          Widget box(double h, {double? w}) =>
              Container(height: h, width: w, decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(10)));
          return ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              box(110),
              const SizedBox(height: 14),
              for (var i = 0; i < 4; i++) ...[
                Row(children: [
                  Container(width: 46, height: 46, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [box(14, w: 160), const SizedBox(height: 8), box(11)])),
                ]),
                const SizedBox(height: 18),
              ],
            ],
          );
        },
      );
}

/// Apparition douce (fondu + glissement) décalée selon l'index.
class Reveal extends StatelessWidget {
  final int index;
  final Widget child;
  const Reveal({super.key, this.index = 0, required this.child});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 380 + math.min(index, 8) * 70),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: c)),
        child: child,
      );
}

// ───────────────────────── Navigation ─────────────────────────

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  const NavItem(this.icon, this.activeIcon, this.label, {this.badge = 0});
}

/// Barre de navigation flottante.
class FloatNav extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;
  const FloatNav({super.key, required this.items, required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Em.line),
            boxShadow: Em.shadow(.14),
          ),
          child: Row(children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      gradient: i == index ? Em.heroGradient : null,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(i == index ? items[i].activeIcon : items[i].icon,
                          size: 23, color: i == index ? Colors.white : Em.ink3),
                      const SizedBox(height: 2),
                      Text(items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11,
                              height: 1.2,
                              fontWeight: i == index ? FontWeight.w800 : FontWeight.w500,
                              color: i == index ? Colors.white : Em.ink3)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
}

/// Bouton rond translucide pour les en-têtes verts.
class GlassButton extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final VoidCallback onTap;
  final int badge;
  const GlassButton({super.key, this.icon, this.text, required this.onTap, this.badge = 0});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            height: 42,
            constraints: const BoxConstraints(minWidth: 42),
            padding: EdgeInsets.symmetric(horizontal: text != null ? 14 : 0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(21),
              border: Border.all(color: Colors.white.withValues(alpha: .22)),
            ),
            child: Center(
              widthFactor: 1,
              child: text != null
                  ? Text(text!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13))
                  : Icon(icon, color: Colors.white, size: 22),
            ),
          ),
          if (badge > 0)
            PositionedDirectional(
              top: -3,
              end: -3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    gradient: Em.goldGradient, borderRadius: BorderRadius.circular(10), border: Border.all(color: Em.dark, width: 1.5)),
                child: Text('$badge', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Em.deep)),
              ),
            ),
        ]),
      );
}

// ───────────────────────── Graphiques ─────────────────────────

/// Anneau de progression animé (moyenne, solde…).
class RingGauge extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final double size;
  final Widget center;
  const RingGauge({super.key, required this.value, required this.color, this.size = 116, required this.center});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1)),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => CustomPaint(painter: _RingPainter(v, color), child: Center(child: center)),
        ),
      );
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  _RingPainter(this.v, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    const w = 11.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(w / 2);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()..color = color.withValues(alpha: .14)..style = PaintingStyle.stroke..strokeWidth = w);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false,
        Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.v != v || old.color != color;
}

/// Barre de progression arrondie.
class Bar extends StatelessWidget {
  final double value;
  final Color color;
  final double h;
  const Bar(this.value, {super.key, this.color = Em.primary, this.h = 7});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(h),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1)),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(
              value: v, minHeight: h, color: color, backgroundColor: color.withValues(alpha: .14)),
        ),
      );
}

Color scoreColor(double ratio) => ratio >= .7 ? Em.success : (ratio >= .5 ? Em.warning : Em.danger);
