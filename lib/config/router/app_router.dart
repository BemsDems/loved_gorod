import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:loved_gorod/features/auth/presentation/pages/login_screen.dart';
import 'package:loved_gorod/features/auth/presentation/pages/register_screen.dart';
import 'package:loved_gorod/features/auth/presentation/pages/splash_screen.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issues_map/presentation/pages/map_screen.dart';
import 'package:loved_gorod/features/issue/presentation/pages/create_issue_screen.dart';
import 'package:loved_gorod/features/issue/presentation/pages/issue_detail_screen.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';

part 'app_router.gr.dart';

/// Защищает маршруты от неавторизованного доступа.
/// Явная навигация (login → map, logout → login) выполняется в UI через BlocListener.
class AuthGuard extends AutoRouteGuard {
  final UserBloc userBloc;

  AuthGuard({required this.userBloc});

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    if (userBloc.state is UserAuthenticated) {
      resolver.next(true);
    } else {
      router.push(const LoginRoute());
    }
  }
}

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  final UserBloc userBloc;

  AppRouter({required this.userBloc});

  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: SplashRoute.page, initial: true),
        AutoRoute(page: LoginRoute.page),
        AutoRoute(page: RegisterRoute.page),
        AutoRoute(
          page: MapRoute.page,
          guards: [AuthGuard(userBloc: userBloc)],
        ),
        AutoRoute(page: CreateIssueRoute.page),
        AutoRoute(page: IssueDetailRoute.page),
      ];
}
