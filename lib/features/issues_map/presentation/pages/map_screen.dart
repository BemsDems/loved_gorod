import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issues_map/presentation/cubit/geocoding_cubit.dart';
import 'package:loved_gorod/features/issues_map/presentation/bloc/issues_map_bloc.dart';

import '../components/creation_preview_card.dart';
import '../components/issue_preview_card.dart';
import '../components/loading_overlay.dart';
import '../components/map_floating_buttons.dart';
import '../components/map_layer.dart';
import '../components/top_bar.dart';

@RoutePage()
class MapScreen extends StatefulWidget implements AutoRouteWrapper {
  const MapScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<IssuesMapBloc>()..add(WatchIssuesMap())),
        BlocProvider(create: (_) => sl<GeocodingCubit>()),
      ],
      child: this,
    );
  }

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  IssueEntity? _selectedIssue;
  LatLng? _creationPoint;

  void _showIssuePreview(IssueEntity issue) {
    setState(() {
      _creationPoint = null;
      _selectedIssue = issue;
    });
    _mapController.move(
      LatLng(issue.latitude, issue.longitude),
      _mapController.camera.zoom,
    );
  }

  Future<void> _selectCreationPoint(LatLng point) async {
    setState(() {
      _selectedIssue = null;
      _creationPoint = point;
    });
    context.read<GeocodingCubit>().getAddress(point);
  }

  void _closeAll() {
    if (_selectedIssue != null || _creationPoint != null) {
      setState(() {
        _selectedIssue = null;
        _creationPoint = null;
      });
      context.read<GeocodingCubit>().reset();
    }
  }

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IssuesMapBloc, IssuesMapState>(
      builder: (context, state) {
        final issues = state is IssuesMapLoaded ? state.issues : <IssueEntity>[];
        final isLoading = state is IssuesMapLoading;

        final isItemSelected = _selectedIssue != null || _creationPoint != null;
        IssueEntity? displaySelectedIssue = _selectedIssue;
        if (_selectedIssue != null) {
          final updated = issues.where((i) => i.id == _selectedIssue!.id);
          if (updated.isNotEmpty) {
            displaySelectedIssue = updated.first;
          }
        }

        return Scaffold(
          body: Stack(
            children: [
              MapLayer(
                mapController: _mapController,
                issues: issues,
                selectedIssue: displaySelectedIssue,
                creationPoint: _creationPoint,
                onIssueTap: _showIssuePreview,
                onMapTap: _closeAll,
                onMapLongPress: _selectCreationPoint,
              ),
              const TopBar(),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                bottom: isItemSelected ? 24 : -350,
                left: 16,
                right: 16,
                child: _buildBottomContent(context, displaySelectedIssue),
              ),
              LoadingOverlay(isLoading: isLoading),
            ],
          ),
          floatingActionButton: isItemSelected
              ? null
              : MapFloatingButtons(
                  mapController: _mapController,
                ),
        );
      },
    );
  }

  Widget _buildBottomContent(BuildContext context, IssueEntity? displaySelectedIssue) {
    if (displaySelectedIssue != null) {
      return IssuePreviewCard(issue: displaySelectedIssue);
    } else if (_creationPoint != null) {
      return BlocBuilder<GeocodingCubit, GeocodingState>(
        builder: (context, state) {
          String address = "";
          bool isLoading = false;

          if (state is GeocodingLoading) {
            address = "Загрузка адреса...";
            isLoading = true;
          } else if (state is GeocodingSuccess) {
            address = state.address;
          } else if (state is GeocodingError) {
            address = "Не удалось определить адрес";
          }

          return CreationPreviewCard(
            point: _creationPoint!,
            address: address,
            isLoading: isLoading,
            onClose: _closeAll,
          );
        },
      );
    }
    return const SizedBox.shrink();
  }
}
