import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../../settings/presentation/widgets/settings_group.dart';
import '../../data/models/prayer_location.dart';
import '../../data/repositories/location_repository.dart';
import '../location_labels.dart';
import '../viewmodels/location_view_model.dart';

class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});

  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}

class _LocationPageState extends ConsumerState<LocationPage> {
  bool _showMalaysia = false;
  String _query = '';

  Future<void> _select(PrayerLocation selected) async {
    final saved = await ref
        .read(locationViewModelProvider.notifier)
        .selectManually(selected);
    if (saved && mounted) {
      setState(() {
        _showMalaysia = false;
        _query = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final location = ref.watch(locationViewModelProvider);
    final current = location.value ?? const PrayerLocationState();
    final enabled = !location.isLoading && !current.isSaving;
    final malaysiaSelected = current.selection?.countryCode == 'MY';
    final singaporeSelected = current.selection?.countryCode == 'SG';
    final zones = _showMalaysia ? ref.watch(malaysiaZonesProvider) : null;
    final matches = zones?.value?.where((zone) {
      final filter = _query.trim().toLowerCase();
      final label = '${zone.zoneCode} ${zone.region} ${zone.areaDescription}';
      return label.toLowerCase().contains(filter);
    }).toList();

    return AdaptiveScaffold(
      backgroundColor: context.resolve(MihrabTheme.background),
      appBar: AdaptiveAppBar(
        title: strings.locationTitle,
        useNativeToolbar: true,
      ),
      body: FoundationPage(
        children: [
          SettingsGroup(
            title: strings.locationSelected,
            footer: current.issue?.message,
            children: [
              FoundationRow(
                title: current.headerTitle,
                icon: MihrabGlyph.location,
                value: Text(current.detail),
              ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.locationAutomatic,
            footer: strings.locationAutomaticFooter,
            children: [
              if (current.isManual)
                // Manual choices stay until the user switches back here.
                _LocationOption(
                  title: strings.locationUseAutomatic,
                  detail: strings.locationReplacesManual,
                  action: enabled
                      ? () => ref
                            .read(locationViewModelProvider.notifier)
                            .useAutomatic()
                      : null,
                )
              else
                _LocationOption(
                  title: current.isLocating
                      ? strings.locationChecking
                      : strings.locationRefresh,
                  action: enabled && !current.isLocating
                      ? () => ref
                            .read(locationViewModelProvider.notifier)
                            .refresh(requestPermission: true, force: true)
                      : null,
                ),
            ],
          ),
          const SizedBox(height: MihrabTheme.space20),
          SettingsGroup(
            title: strings.locationChooseManually,
            children: [
              _LocationOption(
                title: strings.locationMalaysia,
                detail: strings.locationPrayerZones,
                selected: malaysiaSelected && current.isManual,
                action: enabled
                    ? () => setState(() {
                        _showMalaysia = !_showMalaysia;
                        _query = '';
                      })
                    : null,
              ),
              _LocationOption(
                title: strings.locationSingapore,
                detail: strings.locationNational,
                selected: singaporeSelected && current.isManual,
                action: enabled
                    ? () => _select(PrayerLocation.singapore)
                    : null,
              ),
            ],
          ),
          if (_showMalaysia) ...[
            const SizedBox(height: MihrabTheme.space20),
            FoundationHeading(strings.locationMalaysianZones),
            const SizedBox(height: MihrabTheme.space8),
            if (zones?.isLoading ?? false)
              Semantics(
                label: strings.locationLoadingZones,
                child: const CupertinoActivityIndicator(),
              )
            else if (zones?.hasError ?? false)
              SettingsGroup(
                title: strings.locationZonesUnavailable,
                footer: strings.locationCheckConnection,
                children: [
                  _LocationOption(
                    title: strings.commonRetry,
                    action: () => ref.invalidate(malaysiaZonesProvider),
                  ),
                ],
              )
            else ...[
              CupertinoSearchTextField(
                placeholder: strings.locationFindZone,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: MihrabTheme.space8),
              if (matches?.isEmpty ?? false)
                Text(strings.locationNoMatch)
              else
                SettingsGroup(
                  title: strings.locationMatching,
                  children: [
                    for (final zone in matches ?? const <PrayerLocation>[])
                      _LocationOption(
                        title: '${zone.zoneCode} · ${zone.region}',
                        detail: zone.areaDescription,
                        selected:
                            current.isManual &&
                            current.selection?.zoneCode == zone.zoneCode,
                        action: enabled ? () => _select(zone) : null,
                      ),
                  ],
                ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LocationOption extends StatelessWidget {
  const _LocationOption({
    required this.title,
    required this.action,
    this.detail,
    this.selected = false,
  });

  final String title;
  final VoidCallback? action;
  final String? detail;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: action,
        child: FoundationRow(
          title: title,
          value: detail == null ? null : Text(detail!),
          trailing: selected
              ? const MihrabIcon(
                  MihrabGlyph.selected,
                  color: MihrabTheme.accent,
                )
              : null,
        ),
      ),
    );
  }
}
