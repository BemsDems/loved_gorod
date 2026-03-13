import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/config/router/app_router.dart';

/// Splash экран — показывается при старте пока UserBloc проверяет сессию.
/// Автоматически перенаправляет:
/// - Авторизован → MapRoute
/// - Не авторизован → LoginRoute
@RoutePage()
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserAuthenticated) {
          context.router.replaceAll([const MapRoute()]);
        } else if (state is UserUnauthenticated) {
          context.router.replaceAll([const LoginRoute()]);
        }
      },
      child: const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Загрузка...'),
            ],
          ),
        ),
      ),
    );
  }
}
