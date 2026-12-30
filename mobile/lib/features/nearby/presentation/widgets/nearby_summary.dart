import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../data/models/nearby_models.dart';
import '../../data/services/map_launcher.dart';
import '../../domain/nearby_formatters.dart';

// Search facts plus the always-visible OpenStreetMap attribution.
class NearbySummary extends ConsumerWidget {
  const NearbySummary({
    super.key,
    required this.result,
    required this.isPrecise,
  });

  final NearbyResult result;
  final bool isPrecise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final style = MihrabTheme.detail.copyWith(color: secondary);
    final count = result.places.length;
    final strings = context.l10n;
    final radius = formatRadius(result.radiusUsedMeters);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: MihrabTheme.space16,
        vertical: MihrabTheme.space8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              count == 1
                  ? strings.nearbyCountOne(count, radius)
                  : strings.nearbyCountMany(count, radius),
              style: MihrabTheme.heading.copyWith(
                color: context.resolve(MihrabTheme.text),
              ),
            ),
          ),
          Text(
            strings.nearbyStraightLineNote +
                (result.truncated ? strings.nearbyCapped : ''),
            style: style,
          ),
          if (!isPrecise)
            Text(
              strings.nearbyApproximate,
              style: style.copyWith(
                color: context.resolve(MihrabTheme.warning),
              ),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => ref
                .read(mapLauncherProvider)
                .open(Uri.parse(result.attributionUrl)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: MihrabTheme.touchTarget,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  link: true,
                  label: strings.nearbyAttributionSemantics(
                    result.attributionText,
                  ),
                  excludeSemantics: true,
                  child: Text(
                    result.attributionText,
                    style: style.copyWith(
                      color: context.resolve(MihrabTheme.accent),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
