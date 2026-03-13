import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/config/router/app_router.dart';
import 'package:loved_gorod/shared/theme/context_extension.dart';

class MapFloatingButtons extends StatelessWidget {
  final MapController mapController;

  const MapFloatingButtons({
    super.key,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FloatingActionButton(
          heroTag: "create",
          backgroundColor: Theme.of(context).colorScheme.primary,
          elevation: 4,
          onPressed: () => context.router.push(CreateIssueRoute()),
          child: Icon(Icons.add, color: context.customColors.bgSurface),
        ),
        const SizedBox(height: 12),
        FloatingActionButton.small(
          heroTag: "locate",
          backgroundColor: context.customColors.bgSurface,
          elevation: 2,
          onPressed: () async {
            final pos = await Geolocator.getCurrentPosition();
            mapController.move(LatLng(pos.latitude, pos.longitude), 16);
          },
          child:
              Icon(Icons.my_location, color: context.customColors.textPrimary),
        ),
      ],
    );
  }
}
