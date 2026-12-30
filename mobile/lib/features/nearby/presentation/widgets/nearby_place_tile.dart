import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../data/models/nearby_models.dart';
import '../../data/services/map_launcher.dart';
import '../../domain/nearby_formatters.dart';

// One mosque row: name, optional address, straight-line distance, Directions.
class NearbyPlaceTile extends ConsumerWidget {
  const NearbyPlaceTile({super.key, required this.place, this.onTap});

  final NearbyPlace place;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final name = place.name ?? context.l10n.nearbyUnnamed;
    final distance = context.l10n.nearbyStraightLine(
      formatDistance(place.distanceMeters),
    );
    final address = place.address;
    return Semantics(
      container: true,
      label: [name, ?address, distance].join(', '),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MihrabTheme.touchTarget),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MihrabTheme.space16,
                    vertical: MihrabTheme.space8,
                  ),
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: MihrabTheme.body.copyWith(
                            color: context.resolve(MihrabTheme.text),
                            fontStyle: place.name == null
                                ? FontStyle.italic
                                : null,
                          ),
                        ),
                        if (address != null)
                          Text(
                            address,
                            style: MihrabTheme.detail.copyWith(
                              color: secondary,
                            ),
                          ),
                        Text(
                          distance,
                          style: MihrabTheme.detail
                              .merge(MihrabTheme.time)
                              .copyWith(color: secondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            CupertinoButton(
              minimumSize: const Size.square(MihrabTheme.touchTarget),
              padding: const EdgeInsets.symmetric(
                horizontal: MihrabTheme.space12,
              ),
              onPressed: () => showDirections(context, ref, place),
              child: Semantics(
                label: context.l10n.nearbyDirectionsTo(name),
                excludeSemantics: true,
                child: Text(context.l10n.nearbyDirections),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Open the only available app, or let the user choose when several exist.
Future<void> showDirections(
  BuildContext context,
  WidgetRef ref,
  NearbyPlace place,
) async {
  final launcher = ref.read(mapLauncherProvider);
  final targets = await launcher.targetsFor(
    place.latitude,
    place.longitude,
    name: place.name,
  );
  if (!context.mounted) return;
  if (targets.length == 1) {
    await launcher.open(targets.first.uri);
    return;
  }
  await showCupertinoModalPopup<void>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      title: Text(context.l10n.nearbyOpenDirectionsIn),
      actions: [
        for (final target in targets)
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(sheetContext).pop();
              launcher.open(target.uri);
            },
            child: Text(target.label),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.of(sheetContext).pop(),
        child: Text(context.l10n.commonCancel),
      ),
    ),
  );
}
