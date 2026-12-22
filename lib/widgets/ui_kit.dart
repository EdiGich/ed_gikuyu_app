import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import 'common.dart';

// Shared pieces for the app's look: the deep, textured cards of the proverbs
// deck, the circle icons and white-circle arrow of the floating nav, and the
// kente stripe. Pages build from these so they read as one app.

/// Card colours, deep enough for white text: forest, terracotta, ochre, lake, earth.
class AppPalettes {
  static const forest = [Color(0xFF2D5A43), Color(0xFF14301F)];
  static const terracotta = [Color(0xFFB34E32), Color(0xFF632212)];
  static const ochre = [Color(0xFF946512), Color(0xFF4A2F07)];
  static const lake = [Color(0xFF2A5A5E), Color(0xFF0F2B31)];
  static const earth = [Color(0xFF4D3C30), Color(0xFF1D140E)];
  static const all = <List<Color>>[forest, terracotta, ochre, lake, earth];
  /// Indigo dusk, kept out of [all]: the idioms' own colour.
  static const dusk = [Color(0xFF4A3F7A), Color(0xFF1E1938)];

  /// A palette picked by a stable number (a proverb id, a list index), so
  /// neighbouring items differ and the same item always looks the same.
  static List<Color> pick(int n) => all[n % all.length];

  /// A deep two-stop gradient from one accent colour, for colours outside [all].
  static List<Color> fromAccent(Color c) => [c, Color.lerp(c, Colors.black, .45)!];
}

/// Faint rows of diamonds, in the spirit of the kente stripe.
class DiamondTexturePainter extends CustomPainter {
  const DiamondTexturePainter({this.color = const Color(0x0FFFFFFF), this.step = 30, this.radius = 5});
  final Color color;
  final double step, radius;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    var row = 0;
    for (var y = step / 2; y < size.height; y += step, row++) {
      for (var x = (row.isEven ? step / 2 : step); x < size.width; x += step) {
        canvas.drawPath(Path()
          ..moveTo(x, y - radius)..lineTo(x + radius, y)..lineTo(x, y + radius)..lineTo(x - radius, y)..close(), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DiamondTexturePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.step != step || oldDelegate.radius != radius;
}

/// Gradient with the diamond texture: the background of every textured card.
class TexturedBackground extends StatelessWidget {
  const TexturedBackground({super.key, required this.colors});
  final List<Color> colors;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
        ),
        child: const CustomPaint(painter: DiamondTexturePainter()),
      );
}

/// A deep, textured hero card with white content. Use it for the one or two
/// most important things on a page, so it stays special.
class TexturedCard extends StatelessWidget {
  const TexturedCard({super.key, required this.child, this.colors = AppPalettes.forest,
    this.padding = const EdgeInsets.all(20), this.radius = 28, this.onTap, this.semanticLabel});
  final Widget child;
  final List<Color> colors;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Stack(children: [
      Positioned.fill(child: TexturedBackground(colors: colors)),
      // Darken towards the bottom-left, where text usually sits.
      const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topRight, end: Alignment.bottomLeft,
        colors: [Color(0x00000000), Color(0x40000000)])))),
      Padding(padding: padding, child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: child)),
    ]);
    return Semantics(
      button: onTap != null, label: semanticLabel, container: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null ? content : InkWell(onTap: onTap, splashColor: Colors.white12, child: content),
        ),
      ),
    );
  }
}

/// A light tile that floats a little off the page: round corners, a soft shadow
/// instead of a border, and a few faint diamonds in the top-right corner.
class RaisedTile extends StatelessWidget {
  const RaisedTile({super.key, required this.child, this.color = AppColors.surface,
    this.accent = AppColors.terracotta, this.padding = const EdgeInsets.all(14), this.radius = 22, this.onTap, this.textured = true});
  final Widget child;
  final Color color, accent;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  /// The corner diamonds; turn off for long lists of repeated tiles.
  final bool textured;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final content = Stack(children: [
      if (textured) Positioned(top: 0, right: 0, width: 84, height: 60, child: ExcludeSemantics(child: CustomPaint(
        painter: DiamondTexturePainter(color: AppColors.foreground(context, accent).withValues(alpha: dark ? .14 : .10), step: 16, radius: 3.5)))),
      Padding(padding: padding, child: child),
    ]);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .30 : .07), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: AppColors.adapt(context, color),
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// An icon inside a filled circle, like the selected tab of the nav bar.
/// [onDark] gives a frosted circle with a white icon for textured cards.
class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, this.glyph, this.color = AppColors.terracotta, this.size = 44, this.onDark = false})
    : assert(icon != null || glyph != null);
  final IconData? icon;
  /// A drawn icon such as [MugumoIcon], instead of [icon].
  final Widget? glyph;
  final Color color;
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final fg = onDark ? Colors.white : AppColors.foreground(context, color);
    return ExcludeSemantics(child: Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark ? Colors.white.withValues(alpha: .16) : fg.withValues(alpha: .14),
        border: onDark ? Border.all(color: Colors.white.withValues(alpha: .35)) : null,
      ),
      child: IconTheme(data: IconThemeData(size: size * .48, color: fg), child: glyph ?? Icon(icon)),
    ));
  }
}

/// A round button on the page background, e.g. Settings on the home page.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: dark ? .30 : .08), blurRadius: 14, offset: const Offset(0, 4))]),
      child: Material(
        color: AppColors.adapt(context, AppColors.surface),
        shape: const CircleBorder(),
        child: IconButton(tooltip: tooltip, onPressed: onPressed,
          icon: Icon(icon, size: 21, color: AppColors.adapt(context, AppColors.ink))),
      ),
    );
  }
}

/// The main action of a card: a rounded pill with the arrow in a circle at the
/// end, echoing the nav bar. [onDark] is for textured cards (cream pill, green
/// circle); otherwise it is a green pill with a white circle.
class ArrowPillButton extends StatelessWidget {
  const ArrowPillButton({super.key, required this.label, required this.onPressed, this.onDark = false});
  final String label;
  final VoidCallback? onPressed;
  final bool onDark;
  @override
  Widget build(BuildContext context) {
    final pill = onDark ? AppColors.bg : AppColors.green;
    final text = onDark ? AppColors.green : Colors.white;
    final circle = onDark ? AppColors.green : Colors.white;
    final arrow = onDark ? Colors.white : AppColors.green;
    return Semantics(
      button: true, label: label, excludeSemantics: true, enabled: onPressed != null,
      child: Opacity(opacity: onPressed == null ? .5 : 1, child: Material(
        color: pill,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
            child: Row(children: [
              Expanded(child: Text(label, style: TextStyle(color: text, fontWeight: FontWeight.w700, fontSize: 16))),
              const SizedBox(width: 10),
              Container(width: 44, height: 44, decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
                child: Icon(LucideIcons.arrowRight, color: arrow, size: 20)),
            ]),
          ),
        ),
      )),
    );
  }
}

/// A small white-circle arrow for the end of a tile or list row.
class ArrowCircle extends StatelessWidget {
  const ArrowCircle({super.key, this.color = AppColors.terracotta, this.size = 32, this.onDark = false});
  final Color color;
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: onDark ? Colors.white : AppColors.adapt(context, AppColors.bg),
        ),
        child: Icon(LucideIcons.chevronRight, size: size * .55,
          color: onDark ? AppColors.ink : AppColors.foreground(context, color)),
      ));
}

/// Section title with a short kente stripe under it. The full-width stripe
/// stays under page titles only.
class KenteHeading extends StatelessWidget {
  const KenteHeading(this.label, {super.key, this.action, this.onAction});
  final String label;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(label, style: Theme.of(context).textTheme.titleLarge)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
        const SizedBox(height: 4),
        const SizedBox(width: 55, child: KenteStripe()),
      ]);
}

/// Rows inside one rounded card, divided by thin lines (like the songs list).
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children, this.dividerIndent = 72});
  final List<Widget> children;
  final double dividerIndent;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final line = AppColors.adapt(context, AppColors.line);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .30 : .07), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: AppColors.adapt(context, AppColors.surface),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: dividerIndent, color: line),
            children[i],
          ],
        ]),
      ),
    );
  }
}

/// A row for a [GroupedCard]: icon in a circle, title and detail, arrow circle.
class GroupedRow extends StatelessWidget {
  const GroupedRow({super.key, this.icon, this.glyph, required this.title, this.subtitle,
    this.accent = AppColors.terracotta, this.onTap, this.trailing}) : assert(icon != null || glyph != null);
  final IconData? icon;
  /// A drawn icon such as [MugumoIcon], instead of [icon].
  final Widget? glyph;
  final String title;
  final String? subtitle;
  final Color accent;
  final VoidCallback? onTap;
  /// Replaces the arrow circle, e.g. with a delete button.
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            IconBubble(icon, glyph: glyph, color: accent, size: 44),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(subtitle!, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
              ],
            ])),
            const SizedBox(width: 8),
            trailing ?? (onTap == null ? const SizedBox.shrink() : ArrowCircle(color: accent, size: 30)),
          ]),
        ),
      );
}

/// A number with its label and icon, for stat grids.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.value, required this.label, this.icon, this.glyph, this.accent = AppColors.terracotta})
    : assert(icon != null || glyph != null);
  final String value, label;
  final IconData? icon;
  /// A drawn icon such as [MugumoIcon], instead of [icon].
  final Widget? glyph;
  final Color accent;
  @override
  Widget build(BuildContext context) => RaisedTile(
        accent: accent, padding: const EdgeInsets.all(12), radius: 18,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconBubble(icon, glyph: glyph, color: accent, size: 34),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.adapt(context, AppColors.ink))),
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.adapt(context, AppColors.muted))),
        ]),
      );
}

/// Lays tiles out in equal columns: three across, two when narrow or with large text.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children, this.spacing = 10});
  final List<Widget> children;
  final double spacing;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = c.maxWidth < 330 * scale ? 2 : 3;
        final rows = <Widget>[];
        for (var i = 0; i < children.length; i += columns) {
          if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
          rows.add(IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: spacing),
              Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink()),
            ],
          ])));
        }
        return Column(children: rows);
      });
}

/// A frosted pill for textured cards: an icon and a short label.
class GlassChip extends StatelessWidget {
  const GlassChip({super.key, required this.label, this.icon, this.dim = false});
  final String label;
  final IconData? icon;
  /// A locked achievement: fainter, so earned ones stand out.
  final bool dim;
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: dim ? .6 : 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: dim ? .08 : .16),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white.withValues(alpha: .35)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 15, color: Colors.white), const SizedBox(width: 6)],
            Flexible(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
          ]),
        ),
      );
}

/// One choice in a [showChoiceSheet].
class ChoiceOption<T> {
  const ChoiceOption({required this.value, required this.title, required this.subtitle,
    required this.icon, this.suggested = false, this.enabled = true});
  final T value;
  final String title, subtitle;
  final IconData icon;
  final bool suggested, enabled;
}

/// A bottom sheet with a drag handle, a header (icon, title, description) and
/// a list of raised choices. Returns the chosen value, or null if dismissed.
Future<T?> showChoiceSheet<T>(BuildContext context, {
  required String title, String? description, required String prompt,
  required IconData icon, Color accent = AppColors.green, required List<ChoiceOption<T>> options,
}) => showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppColors.adapt(context, AppColors.bg),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .85),
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconBubble(icon, color: accent, size: 52),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: Theme.of(sheet).textTheme.headlineSmall),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(description, style: TextStyle(color: AppColors.adapt(sheet, AppColors.muted))),
                ],
              ])),
            ]),
            const SizedBox(height: 18),
            Text(prompt.toUpperCase(), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600,
              letterSpacing: .6, color: AppColors.adapt(sheet, AppColors.muted))),
            const SizedBox(height: 4),
            const SizedBox(width: 40, child: KenteStripe()),
            const SizedBox(height: 14),
            for (final o in options) ...[
              _ChoiceRow(option: o, accent: accent, onTap: o.enabled ? () => Navigator.pop(sheet, o.value) : null),
              const SizedBox(height: 10),
            ],
          ]),
        ),
      ),
    );

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({required this.option, required this.accent, required this.onTap});
  final ChoiceOption<T> option;
  final Color accent;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    final fg = AppColors.foreground(context, accent);
    return Opacity(
      opacity: option.enabled ? 1 : .45,
      child: Semantics(
        button: true, enabled: option.enabled,
        label: '${option.title}. ${option.subtitle}${option.suggested ? '. Suggested' : ''}', excludeSemantics: true,
        child: Container(
          decoration: option.suggested ? BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: fg.withValues(alpha: .55), width: 1.5)) : null,
          child: RaisedTile(
            accent: accent, onTap: onTap, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              IconBubble(option.icon, color: accent, size: 42),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(option.title, style: Theme.of(context).textTheme.titleMedium),
                  if (option.suggested) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: fg.withValues(alpha: .14), borderRadius: BorderRadius.circular(99)),
                    child: Text('Suggested', style: TextStyle(color: fg, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 2),
                Text(option.subtitle, style: TextStyle(color: muted, fontSize: 13)),
              ])),
              const SizedBox(width: 8),
              ArrowCircle(color: accent),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Inner pages: lessons, practice, games in progress, backup, appearance.

/// A plain app bar on the page background, so inner pages feel continuous
/// with the cards below rather than boxed in by a coloured bar.
PreferredSizeWidget flatAppBar(BuildContext context, {Widget? title, List<Widget>? actions, bool automaticallyImplyLeading = true}) => AppBar(
  title: title, actions: actions, automaticallyImplyLeading: automaticallyImplyLeading,
  backgroundColor: AppColors.adapt(context, AppColors.bg), surfaceTintColor: Colors.transparent,
  elevation: 0, scrolledUnderElevation: 0, foregroundColor: AppColors.adapt(context, AppColors.ink),
  titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
);

/// The textured card at the top of an inner page: a small uppercase eyebrow
/// with an optional icon, a title, a line of detail, and anything below.
class PageHero extends StatelessWidget {
  const PageHero({super.key, this.eyebrow, required this.title, this.subtitle, this.icon,
    this.colors = AppPalettes.forest, this.children = const []});
  final String? eyebrow;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<Color> colors;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => TexturedCard(
    colors: colors,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (icon != null || eyebrow != null) Row(children: [
        if (icon != null) ...[IconBubble(icon!, onDark: true, size: 42), const SizedBox(width: 12)],
        if (eyebrow != null) Expanded(child: Text(eyebrow!.toUpperCase(), style: TextStyle(
          color: Colors.white.withValues(alpha: .85), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.1))),
      ]),
      if (icon != null || eyebrow != null) const SizedBox(height: 14),
      Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, height: 1.2)),
      if (subtitle != null) ...[
        const SizedBox(height: 6),
        Text(subtitle!, style: TextStyle(color: Colors.white.withValues(alpha: .88), height: 1.4)),
      ],
      ...children,
    ]),
  );
}

/// A gold progress bar for textured cards.
class GoldBar extends StatelessWidget {
  const GoldBar(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) => AppProgressBar(value, color: AppColors.gold, track: Colors.white.withValues(alpha: .22), height: 8);
}

/// How an [AnswerTile] looks once the question is answered.
enum AnswerLook { idle, correct, wrong, faded }

/// One multiple-choice answer: a rounded tile with a letter circle that turns
/// into a tick or a cross once answered.
class AnswerTile extends StatelessWidget {
  const AnswerTile({super.key, required this.label, required this.index, this.look = AnswerLook.idle, this.onTap, this.fontSize = 16});
  final String label;
  /// Position in the list, shown as A, B, C…
  final int index;
  final AnswerLook look;
  final VoidCallback? onTap;
  final double fontSize;
  @override
  Widget build(BuildContext context) {
    final green = AppColors.foreground(context, AppColors.green);
    final red = AppColors.foreground(context, AppColors.terracotta);
    final right = look == AnswerLook.correct, wrong = look == AnswerLook.wrong;
    final bg = AppColors.adapt(context, right ? AppColors.greenTint : wrong ? AppColors.roseTint : AppColors.surface);
    final border = right ? green : wrong ? red : AppColors.adapt(context, AppColors.line);
    final marker = Container(
      width: 32, height: 32, alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle,
        color: right ? AppColors.green : wrong ? AppColors.terracotta : AppColors.adapt(context, AppColors.bg)),
      child: right || wrong
          ? Icon(right ? LucideIcons.check : LucideIcons.x, size: 18, color: Colors.white)
          : Text(String.fromCharCode(65 + index % 26), style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.adapt(context, AppColors.muted))),
    );
    return Semantics(
      button: onTap != null, enabled: onTap != null || look != AnswerLook.idle, excludeSemantics: true,
      label: label, value: right ? 'Correct answer' : wrong ? 'Your answer, incorrect' : null,
      child: Opacity(opacity: look == AnswerLook.faded ? .55 : 1, child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: border, width: right || wrong ? 2 : 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: Row(children: [
            marker,
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: TextStyle(fontSize: fontSize, height: 1.35, color: AppColors.adapt(context, AppColors.ink)))),
          ])),
        )),
      )),
    );
  }
}

/// Feedback after an answer: a green tile with a tick, or a rose tile with a
/// cross, then any detail. Screen readers announce it when it appears.
class ResultTile extends StatelessWidget {
  const ResultTile({super.key, required this.right, required this.title, this.children = const []});
  final bool right;
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final accent = right ? AppColors.green : AppColors.terracotta;
    return Semantics(liveRegion: true, container: true, child: RaisedTile(
      color: right ? AppColors.greenTint : AppColors.roseTint, accent: accent,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconBubble(right ? LucideIcons.check : LucideIcons.rotateCcw, color: accent, size: 40),
        const SizedBox(width: 12),
        Expanded(child: DefaultTextStyle.merge(
          style: TextStyle(color: AppColors.adapt(context, AppColors.ink), height: 1.4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 8, bottom: 4), child: Text(title, style: TextStyle(
              fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.foreground(context, accent)))),
            ...children,
          ]),
        )),
      ]),
    ));
  }
}

/// A [GroupedRow] that is one choice of several, with a radio circle.
class SelectRow extends StatelessWidget {
  const SelectRow({super.key, required this.icon, required this.title, this.subtitle, required this.selected,
    this.onTap, this.accent = AppColors.terracotta});
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true, checked: selected, selected: selected, button: true, enabled: onTap != null,
      label: subtitle == null ? title : '$title. $subtitle', excludeSemantics: true,
      child: GroupedRow(icon: icon, title: title, subtitle: subtitle, accent: accent, onTap: onTap,
        trailing: Container(
          width: 26, height: 26,
          decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? AppColors.green : null,
            border: selected ? null : Border.all(color: AppColors.adapt(context, AppColors.muted), width: 2)),
          child: selected ? Icon(LucideIcons.check, size: 16, color: Colors.white) : null,
        )),
    );
  }
}
