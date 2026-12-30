import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../app/theme/mihrab_icons.dart';
import '../../app/theme/mihrab_theme.dart';

// The scaffold supplies safe areas for the system bars. Extra scroll padding
// lets the last row clear a native tab bar when it floats over the screen.
class FoundationPage extends StatelessWidget {
  const FoundationPage({
    super.key,
    this.hasFloatingTabBar = false,
    this.pinnedHeader,
    required this.children,
  });

  final bool hasFloatingTabBar;
  final Widget? pinnedHeader;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = math.max(
            MihrabTheme.space20,
            (constraints.maxWidth - 560) / 2,
          );
          final padding = EdgeInsets.fromLTRB(
            side,
            MihrabTheme.space12,
            side,
            MihrabTheme.space20 + (hasFloatingTabBar ? 56 : 0),
          );
          final header = pinnedHeader;
          if (header == null) {
            return ListView(padding: padding, children: children);
          }

          // Let the header scroll on short screens and at large text sizes.
          // This gives the prayer list room while keeping the dial at the top.
          final canPin =
              constraints.maxHeight >= 320 &&
              MediaQuery.textScalerOf(context).scale(14) <= 22;
          final headerSurface = ColoredBox(
            color: context.resolve(MihrabTheme.background),
            child: Padding(
              padding: padding.copyWith(bottom: MihrabTheme.space4),
              child: header,
            ),
          );

          return CustomScrollView(
            semanticChildCount: children.length,
            slivers: [
              if (canPin)
                PinnedHeaderSliver(child: headerSurface)
              else
                SliverToBoxAdapter(child: headerSurface),
              SliverPadding(
                padding: padding.copyWith(top: MihrabTheme.space4),
                sliver: SliverList.list(children: children),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Keep the same surface and rounded edge for related content on every screen.
class FoundationGroup extends StatelessWidget {
  const FoundationGroup({
    super.key,
    this.color = MihrabTheme.surface,
    required this.child,
  });

  final CupertinoDynamicColor color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.resolve(color),
        borderRadius: BorderRadius.circular(MihrabTheme.radius),
      ),
      child: child,
    );
  }
}

class FoundationHeading extends StatelessWidget {
  const FoundationHeading(this.title, {super.key, this.icon});

  final String title;
  final MihrabGlyph? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          if (icon case final glyph?) ...[
            MihrabIcon(glyph),
            const SizedBox(width: MihrabTheme.space8),
          ],
          Flexible(
            child: Text(
              title,
              style: MihrabTheme.heading.copyWith(
                color: context.resolve(MihrabTheme.secondaryText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FoundationDivider extends StatelessWidget {
  const FoundationDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MihrabTheme.space16),
      child: Container(
        height: 1 / MediaQuery.devicePixelRatioOf(context),
        color: context.resolve(MihrabTheme.divider),
      ),
    );
  }
}

// A row grows with text size, and shares the space when there is a value.
class FoundationRow extends StatelessWidget {
  const FoundationRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.trailing,
  });

  final String title;

  // Optional quiet second line under the title.
  final String? subtitle;
  final MihrabGlyph? icon;
  final Widget? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    // At large text sizes side-by-side columns get too narrow and words break
    // mid-word, so the value and action stack under the title instead.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.6) {
      return _stacked(context);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MihrabTheme.touchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MihrabTheme.space16,
          vertical: MihrabTheme.space8,
        ),
        child: Row(
          children: [
            if (icon case final glyph?) ...[
              MihrabIcon(glyph),
              const SizedBox(width: MihrabTheme.space12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MihrabTheme.body.copyWith(
                      color: context.resolve(MihrabTheme.text),
                    ),
                  ),
                  if (subtitle case final text?)
                    Text(
                      text,
                      style: MihrabTheme.detail.copyWith(
                        color: context.resolve(MihrabTheme.secondaryText),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: MihrabTheme.space12),
              trailing!,
            ],
            if (value != null) ...[
              const SizedBox(width: MihrabTheme.space12),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: DefaultTextStyle(
                    style: MihrabTheme.detail.copyWith(
                      color: context.resolve(MihrabTheme.secondaryText),
                    ),
                    textAlign: TextAlign.end,
                    child: value!,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Large-text layout: title, subtitle, value and action each on their own line.
  Widget _stacked(BuildContext context) {
    final action = trailing;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: MihrabTheme.touchTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MihrabTheme.space16,
          vertical: MihrabTheme.space8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon case final glyph?) ...[
              MihrabIcon(glyph),
              const SizedBox(width: MihrabTheme.space12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MihrabTheme.body.copyWith(
                      color: context.resolve(MihrabTheme.text),
                    ),
                  ),
                  if (subtitle case final text?)
                    Text(
                      text,
                      style: MihrabTheme.detail.copyWith(
                        color: context.resolve(MihrabTheme.secondaryText),
                      ),
                    ),
                  if (value case final shown?)
                    DefaultTextStyle(
                      style: MihrabTheme.detail.copyWith(
                        color: context.resolve(MihrabTheme.secondaryText),
                      ),
                      child: shown,
                    ),
                  // A Flexible only works inside a Row, so unwrap it here.
                  if (action is Flexible) action.child,
                ],
              ),
            ),
            // Icons and switches stay at the trailing edge.
            if (action != null && action is! Flexible) ...[
              const SizedBox(width: MihrabTheme.space12),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
