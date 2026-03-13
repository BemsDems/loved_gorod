import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class MapLayer extends StatelessWidget {
  final MapController mapController;
  final List<IssueEntity> issues;
  final IssueEntity? selectedIssue;
  final LatLng? creationPoint;
  final Function(IssueEntity) onIssueTap;
  final VoidCallback onMapTap;
  final Function(LatLng) onMapLongPress;

  const MapLayer({
    super.key,
    required this.mapController,
    required this.issues,
    this.selectedIssue,
    this.creationPoint,
    required this.onIssueTap,
    required this.onMapTap,
    required this.onMapLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    const initialPosition = LatLng(43.4853, 43.6070);

    final markers = issues.map((issue) {
      final isResolved = issue.status == IssueStatus.resolved;
      final isSelected = selectedIssue?.id == issue.id;

      return Marker(
        point: LatLng(issue.latitude, issue.longitude),
        width: 140,
        height: 90,
        child: GestureDetector(
          onTap: () => onIssueTap(issue),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isResolved
                        ? context.customColors.bgStatusResolved
                        : colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? colorScheme.primary
                          : context.customColors.bgSurface,
                      width: isSelected ? 3 : 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: isResolved
                        ? context.customColors.statusResolved
                        : colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: context.customColors.bgSurface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 2,
                        offset: Offset(0, 1)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        issue.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();

    final creationMarkers = creationPoint != null
        ? [
            Marker(
              point: creationPoint!,
              width: 50,
              height: 50,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(blurRadius: 10, color: Colors.black26),
                      ],
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
          ]
        : <Marker>[];

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: initialPosition,
        initialZoom: 14.0,
        onTap: (_, __) => onMapTap(),
        onLongPress: (tapPosition, point) => onMapLongPress(point),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.belovedcity.app',
        ),
        MarkerLayer(markers: markers),
        MarkerLayer(markers: creationMarkers),
        CurrentLocationLayer(
          style: LocationMarkerStyle(
            marker: Column(
              children: [
                Icon(Icons.location_on,
                    color: context.customColors.textSecondary, size: 40),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: context.customColors.bgSurface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: context.customColors.border),
                  ),
                  child: const Text("Я",
                      style: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            markerSize: const Size(60, 60),
            showAccuracyCircle: false,
          ),
          alignPositionOnUpdate: AlignOnUpdate.never,
        ),
      ],
    );
  }
}
