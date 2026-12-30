import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/mihrab_icons.dart';
import '../../core/l10n/language_view_model.dart';
import '../../app/theme/mihrab_theme.dart';

// This widget is the main frame that holds our application screens.
// Think of it as the frame around different pictures.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  // Exactly three primary tabs. Settings opens from the toolbar.
  static const _glyphs = [
    MihrabGlyph.prayerTab,
    MihrabGlyph.nearbyTab,
    MihrabGlyph.trackerTab,
  ];

  // GoRouter gives us this object to manage our main tabs.
  final StatefulNavigationShell navigationShell;

  // Change the screen when the user selects a different tab.
  void _onTabSelected(int index) {
    navigationShell.goBranch(
      index,

      // If the user taps the current tab again,
      // return to that tab's starting screen.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  // Build the application frame and its navigation controls.
  @override
  Widget build(BuildContext context) {
    // Decide which title should appear above the current screen.
    final l10n = AppLocalizations.of(context);
    final labels = [l10n.tabPrayer, l10n.tabNearby, l10n.tabTracker];
    // The Tracker page keeps its full name as the screen title.
    final title = [
      l10n.tabPrayer,
      l10n.tabNearby,
      l10n.journalTitle,
    ][navigationShell.currentIndex];
    final usesNativeBar = PlatformInfo.isIOS26OrHigher();

    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      // Create the navigation bar at the top of the application.
      appBar: AdaptiveAppBar(
        title: title,
        useNativeToolbar: true,

        // Add a Settings button to the navigation bar.
        actions: [
          AdaptiveAppBarAction(
            // The native toolbar takes an asset name. Older bars use the widget.
            iosSymbol: MihrabGlyph.settings.nativeAsset,
            iconWidget: Semantics(
              label: l10n.settingsTitle,
              child: const MihrabIcon(
                MihrabGlyph.settings,
                color: MihrabTheme.text,
              ),
            ),
            label: l10n.settingsTitle,

            // Open the settings screen when the button is pressed.
            onPressed: () {
              context.push('/settings');
            },
          ),
        ],
      ),

      // Keep the tab bar full size; never collapse it on scroll.
      minimizeBehavior: TabBarMinimizeBehavior.never,

      // Display whichever main tab is currently selected.
      body: navigationShell,

      // Create the navigation bar at the bottom of the application.
      bottomNavigationBar: AdaptiveBottomNavigationBar(
        useNativeBottomBar: true,
        // Resolved per brightness; the native bar takes a plain colour.
        selectedItemColor: context.resolve(MihrabTheme.accent),

        // Tell the navigation bar which tab is selected.
        selectedIndex: navigationShell.currentIndex,

        // Change screens when the user taps a tab.
        onTap: _onTabSelected,

        items: [
          for (var i = 0; i < _glyphs.length; i++)
            AdaptiveNavigationDestination(
              icon: usesNativeBar
                  ? _glyphs[i].nativeAsset
                  : MihrabIcon(_glyphs[i]),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}
