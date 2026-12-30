import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../shared/widgets/foundation_layout.dart';

// Use the standard iOS group layout with Mihrab's shared surface and spacing.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({
    super.key,
    this.title,
    required this.children,
    this.footer,
    this.icon,
  });

  final String? title;
  final List<Widget> children;
  final String? footer;
  final MihrabGlyph? icon;

  @override
  Widget build(BuildContext context) {
    return CupertinoListSection.insetGrouped(
      header: title == null ? null : FoundationHeading(title!, icon: icon),
      footer: footer == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Text(
                footer!,
                style: MihrabTheme.detail.copyWith(
                  color: context.resolve(MihrabTheme.secondaryText),
                ),
              ),
            ),
      margin: EdgeInsets.zero,
      topMargin: MihrabTheme.space8,
      hasLeading: false,
      dividerMargin: MihrabTheme.space16,
      backgroundColor: context.resolve(MihrabTheme.background),
      separatorColor: context.resolve(MihrabTheme.divider),
      decoration: BoxDecoration(
        color: context.resolve(MihrabTheme.surface),
        borderRadius: BorderRadius.circular(MihrabTheme.radius),
      ),
      children: children,
    );
  }
}
