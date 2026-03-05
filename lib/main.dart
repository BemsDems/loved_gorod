import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loved_gorod/config/router/app_router.dart';
import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/core/utils/app_bloc_observer.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Глобальный логгер BLoC — подключаем до initDI.
  Bloc.observer = AppBlocObserver();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initDI();

  // UserBloc инициализируется сразу: Initialize → getUser() → стейт.
  sl<UserBloc>().add(Initialize());

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Роутер создаётся один раз. UserBloc читается из sl<> — без параметров.
  late final _router = buildAppRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<UserBloc>.value(
      // UserBloc — глобальный singleton, уже создан и запущен в main().
      // BlocProvider.value здесь допустим: мы НЕ создаём BLoC в виджете,
      // а лишь публикуем уже существующий singleton в дерево.
      value: sl<UserBloc>(),
      child: MaterialApp.router(
        title: 'Любимый город',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            primary: const Color.fromRGBO(103, 58, 183, 1),
            secondary: Colors.blueAccent,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ),
    );
  }
}
