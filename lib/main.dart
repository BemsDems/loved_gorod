import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:loved_gorod/core/di/injection_container.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/config/router/app_router.dart';
import 'package:loved_gorod/shared/theme/custom_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await initDI();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<UserBloc>()..add(Initialize()),
      child: MaterialApp.router(
        routerConfig: AppRouter(userBloc: sl<UserBloc>()).config(),
        title: 'Любимый город',
        debugShowCheckedModeBanner: false,
        theme: CustomTheme.light(),
      ),
    );
  }
}
