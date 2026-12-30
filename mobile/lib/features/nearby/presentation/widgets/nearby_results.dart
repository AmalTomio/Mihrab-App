import 'package:apple_maps_flutter_plus/apple_maps_flutter_plus.dart' as maps;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';

import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../../shared/widgets/foundation_layout.dart';
import '../../data/models/nearby_models.dart';
import 'nearby_place_tile.dart';
import 'nearby_summary.dart';

// Map with a draggable sheet, or a plain list (the accessible alternative).
class NearbyResults extends StatefulWidget {
  const NearbyResults({
    super.key,
    required this.result,
    required this.isPrecise,
    required this.hasFloatingTabBar,
    this.banner,
  });

  final NearbyResult result;
  final bool isPrecise;
  final bool hasFloatingTabBar;
  final Widget? banner;

  @override
  State<NearbyResults> createState() => _NearbyResultsState();
}

class _NearbyResultsState extends State<NearbyResults> {
  // Apple MapKit is only available on iOS; other platforms use the list.
  final bool _canMap = defaultTargetPlatform == TargetPlatform.iOS;
  bool _showList = false;
  maps.AppleMapController? _controller;

  @override
  void didUpdateWidget(NearbyResults old) {
    super.didUpdateWidget(old);
    if (!identical(old.result, widget.result)) _fitCamera();
  }

  // Zoom the map to show every result.
  void _fitCamera() {
    final controller = _controller;
    final places = widget.result.places;
    if (controller == null || places.isEmpty) return;
    var south = places.first.latitude, north = south;
    var west = places.first.longitude, east = west;
    for (final p in places) {
      south = p.latitude < south ? p.latitude : south;
      north = p.latitude > north ? p.latitude : north;
      west = p.longitude < west ? p.longitude : west;
      east = p.longitude > east ? p.longitude : east;
    }
    controller.animateCamera(
      south == north && west == east
          ? maps.CameraUpdate.newLatLngZoom(maps.LatLng(south, west), 15)
          : maps.CameraUpdate.newLatLngBounds(
              maps.LatLngBounds(
                southwest: maps.LatLng(south, west),
                northeast: maps.LatLng(north, east),
              ),
              64,
            ),
    );
  }

  void _focus(NearbyPlace place) => _controller?.animateCamera(
    maps.CameraUpdate.newLatLngZoom(
      maps.LatLng(place.latitude, place.longitude),
      16,
    ),
  );

  List<Widget> _tiles({bool focus = false}) => [
    for (final place in widget.result.places)
      NearbyPlaceTile(place: place, onTap: focus ? () => _focus(place) : null),
  ];

  @override
  Widget build(BuildContext context) {
    final showMap = _canMap && !_showList;
    final toggle = _canMap
        ? Padding(
            padding: const EdgeInsets.only(bottom: MihrabTheme.space8),
            child: CupertinoSlidingSegmentedControl<bool>(
              groupValue: _showList,
              onValueChanged: (v) => setState(() {
                _showList = v ?? false;
                _controller = null;
              }),
              children: {
                false: Text(context.l10n.nearbyMap),
                true: Text(context.l10n.nearbyList),
              },
            ),
          )
        : null;
    final summary = NearbySummary(
      result: widget.result,
      isPrecise: widget.isPrecise,
    );
    final surface = context.resolve(MihrabTheme.surface);
    final tabPad = widget.hasFloatingTabBar ? 56.0 : 0.0;

    if (!showMap) {
      return FoundationPage(
        hasFloatingTabBar: widget.hasFloatingTabBar,
        children: [
          ?toggle,
          ?widget.banner,
          FoundationGroup(
            child: Column(
              children: [
                summary,
                for (final tile in _tiles()) ...[
                  const FoundationDivider(),
                  tile,
                ],
              ],
            ),
          ),
        ],
      );
    }

    final places = widget.result.places;
    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: maps.AppleMap(
              initialCameraPosition: maps.CameraPosition(
                target: maps.LatLng(
                  places.first.latitude,
                  places.first.longitude,
                ),
                zoom: 14,
              ),
              myLocationEnabled: true,
              onMapCreated: (c) {
                _controller = c;
                _fitCamera();
              },
              annotations: {
                for (final p in places)
                  maps.Annotation(
                    annotationId: maps.AnnotationId(p.id),
                    position: maps.LatLng(p.latitude, p.longitude),
                    infoWindow: maps.InfoWindow(
                      title: p.name ?? context.l10n.nearbyUnnamed,
                    ),
                  ),
              },
            ),
          ),
          if (toggle != null)
            Positioned(
              top: MihrabTheme.space8,
              left: 0,
              right: 0,
              child: Center(child: toggle),
            ),
          DraggableScrollableSheet(
            initialChildSize: 0.4,
            minChildSize: 0.24,
            maxChildSize: 0.92,
            snap: true,
            builder: (context, scroll) => DecoratedBox(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(MihrabTheme.radius),
                ),
              ),
              child: ListView(
                controller: scroll,
                padding: EdgeInsets.only(bottom: tabPad),
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: MihrabTheme.space8),
                      child: Semantics(
                        label: context.l10n.nearbyDragResize,
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: context.resolve(MihrabTheme.divider),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ?widget.banner,
                  summary,
                  for (final tile in _tiles(focus: true)) ...[
                    const FoundationDivider(),
                    tile,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
