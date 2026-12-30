import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';

// Building blocks for the Settings page only: a quiet section heading, one
// rounded card per section, rows with a green icon tile, and segmented
// choices that fall back to a tick list when the text is very large.

// Above this text scale, side-by-side layouts break words; stack instead.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.6;

// Small sentence-case heading above a section card (native iOS rhythm).
class SettingsHeading extends StatelessWidget {
  const SettingsHeading(this.title, {super.key, this.first = false});

  final String title;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        MihrabTheme.space16,
        first ? MihrabTheme.space8 : MihrabTheme.space32,
        MihrabTheme.space16,
        MihrabTheme.space8,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ).copyWith(color: context.resolve(MihrabTheme.secondaryText)),
        ),
      ),
    );
  }
}

// One rounded card holding a section's rows, with hairlines that start
// after the icon tile so the tiles read as one column.
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children, this.footer});

  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final divider = Padding(
      padding: const EdgeInsetsDirectional.only(start: 58),
      child: Container(
        height: 0.5,
        color: context.resolve(MihrabTheme.divider),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.resolve(MihrabTheme.surface),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) divider,
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (footer case final note?)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MihrabTheme.space16,
              MihrabTheme.space8,
              MihrabTheme.space16,
              0,
            ),
            child: DefaultTextStyle(
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: context.resolve(MihrabTheme.secondaryText),
              ),
              child: note,
            ),
          ),
      ],
    );
  }
}

// The green rounded-square tile that leads every row.
class SettingsIconTile extends StatelessWidget {
  const SettingsIconTile(this.glyph, {super.key});

  final MihrabGlyph glyph;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.resolve(MihrabTheme.accentSurface),
          borderRadius: BorderRadius.circular(8),
        ),
        child: MihrabIcon(glyph, color: MihrabTheme.accent),
      ),
    );
  }
}

// A settings row: icon tile, title (+ optional note), then a value and
// chevron, or a control such as a switch. Tappable when [onTap] is set.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.liveSubtitle = false,
  });

  final MihrabGlyph icon;
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool liveSubtitle;

  @override
  Widget build(BuildContext context) {
    final large = isLargeText(context);
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final note = subtitle;
    final valueText = value == null
        ? null
        : Text(
            value!,
            textAlign: large ? TextAlign.start : TextAlign.end,
            style: TextStyle(fontSize: 17, color: secondary),
          );
    final chevron = onTap == null
        ? null
        : const MihrabIcon(MihrabGlyph.next, color: MihrabTheme.secondaryText);

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            color: context.resolve(MihrabTheme.text),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: 2),
          Semantics(
            liveRegion: liveSubtitle,
            child: Text(
              note,
              style: TextStyle(fontSize: 13, height: 1.35, color: secondary),
            ),
          ),
        ],
        // Large text: the value moves under the title so words never split.
        if (large && valueText != null) ...[
          const SizedBox(height: 2),
          valueText,
        ],
      ],
    );

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          MihrabTheme.space16,
          MihrabTheme.space12,
          MihrabTheme.space12,
          MihrabTheme.space12,
        ),
        child: Row(
          children: [
            SettingsIconTile(icon),
            const SizedBox(width: MihrabTheme.space12),
            Expanded(child: titleBlock),
            if (!large && valueText != null) ...[
              const SizedBox(width: MihrabTheme.space12),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: valueText,
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: MihrabTheme.space12),
              trailing!,
            ],
            if (chevron != null) ...[
              const SizedBox(width: MihrabTheme.space8),
              chevron,
            ],
          ],
        ),
      ),
    );

    final tap = onTap;
    if (tap == null) return row;
    return Semantics(
      button: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: 1,
        onPressed: tap,
        child: row,
      ),
    );
  }
}

// A row whose choices sit in a sliding segmented control under the title.
// With very large text the segments would truncate, so the choices become
// a plain tick list instead.
class SettingsChoiceTile<T extends Object> extends StatelessWidget {
  const SettingsChoiceTile({
    super.key,
    required this.icon,
    required this.title,
    required this.values,
    required this.current,
    required this.labelOf,
    required this.onSelect,
    this.enabled = true,
  });

  final MihrabGlyph icon;
  final String title;
  final List<T> values;
  final T current;
  final String Function(T value) labelOf;
  final void Function(T value) onSelect;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final large = isLargeText(context);
    final text = context.resolve(MihrabTheme.text);
    final header = Row(
      children: [
        SettingsIconTile(icon),
        const SizedBox(width: MihrabTheme.space12),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: TextStyle(fontSize: 17, color: text)),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        MihrabTheme.space16,
        MihrabTheme.space12,
        MihrabTheme.space16,
        MihrabTheme.space12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: MihrabTheme.space12),
          if (large)
            for (final value in values) _tickRow(context, value)
          else
            CupertinoSlidingSegmentedControl<T>(
              groupValue: current,
              backgroundColor: context.resolve(
                CupertinoColors.tertiarySystemFill,
              ),
              thumbColor: context.resolve(
                const CupertinoDynamicColor.withBrightness(
                  color: CupertinoColors.white,
                  darkColor: Color(0xFF3A4540),
                ),
              ),
              onValueChanged: (value) {
                if (enabled && value != null && value != current) {
                  onSelect(value);
                }
              },
              children: {
                for (final value in values)
                  value: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MihrabTheme.space4,
                      vertical: 6,
                    ),
                    child: Text(
                      labelOf(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: value == current
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: text,
                      ),
                    ),
                  ),
              },
            ),
        ],
      ),
    );
  }

  Widget _tickRow(BuildContext context, T value) {
    final selected = value == current;
    return Semantics(
      button: true,
      selected: selected,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, MihrabTheme.touchTarget),
        onPressed: enabled ? () => onSelect(value) : null,
        child: Row(
          children: [
            Expanded(
              child: Text(
                labelOf(value),
                style: TextStyle(
                  fontSize: 17,
                  color: context.resolve(MihrabTheme.text),
                ),
              ),
            ),
            if (selected)
              const MihrabIcon(MihrabGlyph.selected, color: MihrabTheme.accent),
          ],
        ),
      ),
    );
  }
}
