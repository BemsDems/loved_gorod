// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [CreateIssueScreen]
class CreateIssueRoute extends PageRouteInfo<CreateIssueRouteArgs> {
  CreateIssueRoute({
    Key? key,
    LatLng? selectedLocation,
    String? initialAddress,
    List<PageRouteInfo>? children,
  }) : super(
         CreateIssueRoute.name,
         args: CreateIssueRouteArgs(
           key: key,
           selectedLocation: selectedLocation,
           initialAddress: initialAddress,
         ),
         initialChildren: children,
       );

  static const String name = 'CreateIssueRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CreateIssueRouteArgs>(
        orElse: () => const CreateIssueRouteArgs(),
      );
      return CreateIssueScreen(
        key: args.key,
        selectedLocation: args.selectedLocation,
        initialAddress: args.initialAddress,
      );
    },
  );
}

class CreateIssueRouteArgs {
  const CreateIssueRouteArgs({
    this.key,
    this.selectedLocation,
    this.initialAddress,
  });

  final Key? key;

  final LatLng? selectedLocation;

  final String? initialAddress;

  @override
  String toString() {
    return 'CreateIssueRouteArgs{key: $key, selectedLocation: $selectedLocation, initialAddress: $initialAddress}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CreateIssueRouteArgs) return false;
    return key == other.key &&
        selectedLocation == other.selectedLocation &&
        initialAddress == other.initialAddress;
  }

  @override
  int get hashCode =>
      key.hashCode ^ selectedLocation.hashCode ^ initialAddress.hashCode;
}

/// generated route for
/// [IssueDetailScreen]
class IssueDetailRoute extends PageRouteInfo<IssueDetailRouteArgs> {
  IssueDetailRoute({
    Key? key,
    required IssueEntity issue,
    List<PageRouteInfo>? children,
  }) : super(
         IssueDetailRoute.name,
         args: IssueDetailRouteArgs(key: key, issue: issue),
         initialChildren: children,
       );

  static const String name = 'IssueDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<IssueDetailRouteArgs>();
      return IssueDetailScreen(key: args.key, issue: args.issue);
    },
  );
}

class IssueDetailRouteArgs {
  const IssueDetailRouteArgs({this.key, required this.issue});

  final Key? key;

  final IssueEntity issue;

  @override
  String toString() {
    return 'IssueDetailRouteArgs{key: $key, issue: $issue}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! IssueDetailRouteArgs) return false;
    return key == other.key && issue == other.issue;
  }

  @override
  int get hashCode => key.hashCode ^ issue.hashCode;
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<void> {
  const LoginRoute({List<PageRouteInfo>? children})
    : super(LoginRoute.name, initialChildren: children);

  static const String name = 'LoginRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoginScreen();
    },
  );
}

/// generated route for
/// [MapScreen]
class MapRoute extends PageRouteInfo<void> {
  const MapRoute({List<PageRouteInfo>? children})
    : super(MapRoute.name, initialChildren: children);

  static const String name = 'MapRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const MapScreen());
    },
  );
}

/// generated route for
/// [RegisterScreen]
class RegisterRoute extends PageRouteInfo<void> {
  const RegisterRoute({List<PageRouteInfo>? children})
    : super(RegisterRoute.name, initialChildren: children);

  static const String name = 'RegisterRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RegisterScreen();
    },
  );
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
    : super(SplashRoute.name, initialChildren: children);

  static const String name = 'SplashRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SplashScreen();
    },
  );
}
