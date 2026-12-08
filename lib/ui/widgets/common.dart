import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Screen scaffold shared by every page in the app.
///
/// It guarantees the phone rules in one place: safe area around the content,
/// a single-line app bar that cannot clip, an optional bottom action area that
/// stays inside the system navigation bar, and a scrollable body.
class PhoneScaffold extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final Widget child;
  final Widget? bottomBar;
  final bool scrollable;
  final EdgeInsets padding;
  final bool resizeToAvoidBottomInset;

  const PhoneScaffold({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.bottomBar,
    this.scrollable = false,
    this.padding = EdgeInsets.zero,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: actions,
      ),
      body: SafeArea(
        top: false,
        bottom: bottomBar == null,
        child: scrollable
            ? ListView(padding: padding, children: [child])
            : Padding(padding: padding, child: child),
      ),
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: bottomBar!,
            ),
    );
  }
}

/// The single, full-width main action. Kept at the bottom of the screen so it
/// sits under the player's thumb, and always at least 52dp tall.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;

  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size.fromHeight(52)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(label, textAlign: TextAlign.center),
        ),
      ],
    );
    if (filled) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: onPressed, style: style, child: child),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(onPressed: onPressed, style: style, child: child),
    );
  }
}

/// A list of tappable cards, the app's one list idiom on phones.
class CardList extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsets margin;

  const CardList({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final child in children)
          Padding(padding: margin, child: child),
      ],
    );
  }
}

/// One card in a [CardList]. Tall enough for a thumb, wraps its own text.
class CardTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool selected;

  const CardTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final body = Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: selected ? kPanelHigh : kPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? kCrimson.withValues(alpha: 0.55) : const Color(0xFF2A2F3E),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: iconColor ?? kGold),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    height: 1.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Colors.white60,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ] else if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Colors.white38),
          ],
        ],
      ),
    );
    if (onTap == null) return body;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: body,
    );
  }
}

/// Lays out small statistics in columns that never overflow: one, two or three
/// per row depending on available width, with wrapping labels.
class StatsGrid extends StatelessWidget {
  final List<Widget> children;
  final double minCellWidth;
  final double spacing;

  const StatsGrid({
    super.key,
    required this.children,
    this.minCellWidth = 104,
    this.spacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = ((width + spacing) / (minCellWidth + spacing))
            .floor()
            .clamp(1, 4);
        final cellWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: cellWidth, child: child),
          ],
        );
      },
    );
  }
}

/// A labelled number that adapts to half of a phone screen at 1.5x text.
class StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const StatCell({
    super.key,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: kPanelHigh,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 0.6,
              color: Colors.white54,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color ?? Colors.white,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

/// A container for one section of a screen. Titles wrap instead of clipping.
class Panel extends StatelessWidget {
  final String title;
  final Widget child;
  final String? trailing;
  final EdgeInsets padding;

  const Panel({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      decoration: BoxDecoration(
        color: kPanel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2F3E)),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: kGold,
                      height: 1.3,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      trailing!,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white60,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class StatBar extends StatelessWidget {
  final String label;
  final int value;
  final String? caption;
  final Color? color;
  final double max;

  const StatBar({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.color,
    this.max = 100,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (value / max).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 12.5, height: 1.3)),
              ),
              const SizedBox(width: 8),
              Text(
                caption ?? '$value',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color ?? Fmt.moodColor(value),
                  height: 1.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: const Color(0xFF262B39),
              valueColor: AlwaysStoppedAnimation<Color>(color ?? Fmt.moodColor(value)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Retained for existing call sites; prefers [StatCell] for new layouts.
class MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onTap;

  const MiniStat({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = StatCell(label: label, value: value, color: color);
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: content,
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback? onTap;

  const Pill({super.key, required this.text, this.color = kSteel, this.onTap});

  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          color: color,
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
      ),
    );
    if (onTap == null) return body;
    return InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: body);
  }
}

class EmptyNote extends StatelessWidget {
  final String text;

  const EmptyNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.white38, height: 1.35),
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const KeyValueRow(this.label, this.value, {super.key, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12.5, height: 1.3)),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? Colors.white,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A compact secondary action. Always at least 48dp tall for fingers.
class SmallAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  const SmallAction(this.label, {super.key, this.onPressed, this.filled = false});

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size(0, 48)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.2),
      ),
    );
    if (filled) {
      return FilledButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return OutlinedButton(onPressed: onPressed, style: style, child: Text(label));
  }
}

/// Wraps any row of actions so it flows onto extra lines instead of overflowing.
class ActionWrap extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const ActionWrap(this.children, {super.key, this.spacing = 8});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: spacing, runSpacing: spacing, children: children);
  }
}

/// One option in a [showChoiceSheet].
class Choice<T> {
  final T value;
  final String label;
  final String? subtitle;

  const Choice({required this.value, required this.label, this.subtitle});
}

/// The app's single choice sheet: a thumb-reachable, scrollable list of options
/// that never clips a long label or a large text scale.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kPanel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  itemCount: choices.length,
                  itemBuilder: (context, index) {
                    final choice = choices[index];
                    final isSelected = choice.value == selected;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: CardTile(
                        title: choice.label,
                        subtitle: choice.subtitle,
                        selected: isSelected,
                        trailing: Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: isSelected ? kCrimson : Colors.white38,
                        ),
                        onTap: () => Navigator.of(sheetContext).pop(choice.value),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
}
