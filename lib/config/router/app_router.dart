import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:loved_gorod/features/auth/presentation/pages/login_screen.dart';
import 'package:loved_gorod/features/auth/presentation/pages/register_screen.dart';
import 'package:loved_gorod/features/auth/presentation/pages/splash_screen.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';

/// Слушает поток стейтов [UserBloc] и уведомляет GoRouter о пересчёте redirect.
class RouterNotifier extends ChangeNotifier {
  final UserBloc _userBloc;

  RouterNotifier({required UserBloc userBloc}) : _userBloc = userBloc {
    _userBloc.stream.listen((_) => notifyListeners());
  }
}

/// Создаёт роутер приложения. Не принимает BLoC как параметры — читает из sl<>().
GoRouter buildAppRouter() {
  final userBloc = sl<UserBloc>();
  final notifier = RouterNotifier(userBloc: userBloc);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: (context, state) {
      final userState = userBloc.state;
      final location = state.matchedLocation;
      final isOnAuthPage = location == '/login' || location == '/register';
      final isOnSplash = location == '/splash';

      // ignore: avoid_print
      print('[Router] → "$location" | UserBloc: ${userState.runtimeType}');

      if (userState is UserInitial) {
        return isOnSplash ? null : '/splash';
      }
      if (userState is UserUnauthenticated) {
        return isOnAuthPage ? null : '/login';
      }
      if (userState is UserAuthenticated) {
        if (isOnAuthPage || isOnSplash) return '/map';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>(),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>(),
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/map',
        builder: (context, state) => const MapScreen(),
      ),
    ],
  );
}

/// Экран карты с кнопкой выхода.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти',
            onPressed: () => context.read<UserBloc>().add(Logout()),
          ),
        ],
      ),
      body: const Center(child: Text('Карта — в разработке')),
    );
  }
}
