import 'package:cupertino_ui/cupertino_ui.dart';

import '../../app/theme/mihrab_icons.dart';
import '../../app/theme/mihrab_theme.dart';
import 'foundation_layout.dart';

// Used for sections that can reveal more information without leaving the page.
class FoundationDisclosure extends StatefulWidget {
  const FoundationDisclosure({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final MihrabGlyph icon;
  final Widget child;

  @override
  State<FoundationDisclosure> createState() => _FoundationDisclosureState();
}

class _FoundationDisclosureState extends State<FoundationDisclosure> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return FoundationGroup(
      child: Column(
        children: [
          Semantics(
            expanded: _expanded,
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: const Size.square(MihrabTheme.touchTarget),
              pressedOpacity: MihrabTheme.pressedOpacity,
              onPressed: () => setState(() => _expanded = !_expanded),
              child: FoundationRow(
                title: widget.title,
                icon: widget.icon,
                trailing: MihrabIcon(
                  _expanded ? MihrabGlyph.collapse : MihrabGlyph.expand,
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : MihrabTheme.disclosureDuration,
            alignment: Alignment.topCenter,
            curve: Curves.easeOut,
            child: _expanded
                ? Column(children: [const FoundationDivider(), widget.child])
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
