import 'package:cupertino_ui/cupertino_ui.dart';

// Shared colours and measurements keep the screens in step as the app grows.
abstract final class MihrabTheme {
  static const background = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF5F6F3),
    darkColor: Color(0xFF101412),
  );
  static const surface = CupertinoDynamicColor.withBrightness(
    color: CupertinoColors.white,
    darkColor: Color(0xFF1C231F),
  );
  static const accentSurface = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFE3EEE6),
    darkColor: Color(0xFF1E3128),
  );
  static const accent = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF256149),
    darkColor: Color(0xFF95D3AC),
  );
  static const text = CupertinoColors.label;
  static const secondaryText = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF515D55),
    darkColor: Color(0xFFB3BFB6),
  );
  static const warning = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF86551F),
    darkColor: Color(0xFFF1BC7A),
  );
  static const error = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFA0363F),
    darkColor: Color(0xFFFF9CA3),
  );
  static const divider = CupertinoColors.separator;
  static const pressedSurface = CupertinoColors.systemFill;

  static const compassFace = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF174438),
    darkColor: Color(0xFF12362D),
  );
  static const compassRim = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFAD7B3D),
    darkColor: Color(0xFFCA9D59),
  );
  static const compassDetail = CupertinoDynamicColor.withBrightness(
    color: Color(0xFFF5D69B),
    darkColor: Color(0xFFF8DDA8),
  );
  // Ring colour while the phone faces Qibla.
  static const compassAligned = CupertinoDynamicColor.withBrightness(
    color: Color(0xFF3DDC84),
    darkColor: Color(0xFF6EF0A5),
  );

  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space32 = 32.0;
  static const space40 = 40.0;
  static const radius = 12.0;
  static const iconIndicator = 16.0;
  static const iconRow = 20.0;
  static const iconToolbar = 22.0;
  static const iconNavigation = 24.0;
  static const iconFeature = 24.0;
  static const iconStroke = 1.65;
  static const compassDiameter = 80.0;
  // The compact dial in the Prayer header.
  static const miniCompassDiameter = 64.0;
  static const touchTarget = 44.0;
  static const disclosureDuration = Duration(milliseconds: 180);
  static const pressedOpacity = 0.55;

  static const title = TextStyle(fontSize: 22, fontWeight: FontWeight.w600);
  static const body = TextStyle(fontSize: 17);
  static const detail = TextStyle(fontSize: 14);
  static const heading = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
  static const time = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
}

extension MihrabColours on BuildContext {
  Color resolve(CupertinoDynamicColor color) => color.resolveFrom(this);
}
