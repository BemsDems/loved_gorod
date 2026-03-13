import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:loved_gorod/features/issue/data/repository/geocoding_repository_impl.dart';
import 'package:loved_gorod/features/issue/domain/repository/geocoding_repository.dart';
import 'package:loved_gorod/shared/services/auth_status_service.dart';

import 'package:loved_gorod/features/auth/data/repository/auth_repository_impl.dart';
import 'package:loved_gorod/features/auth/domain/repository/auth_repository.dart';
import 'package:loved_gorod/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:loved_gorod/features/user/data/repository/user_repository_impl.dart';
import 'package:loved_gorod/features/user/domain/repository/user_repository.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/features/issue/data/repository/issue_repository_impl.dart';
import 'package:loved_gorod/features/issue/domain/repository/issue_repository.dart';
import 'package:loved_gorod/features/issue/presentation/bloc/issue_bloc.dart';
import 'package:loved_gorod/features/issues_map/presentation/cubit/geocoding_cubit.dart';
import 'package:loved_gorod/features/issues_map/presentation/bloc/issues_map_bloc.dart';
final sl = GetIt.instance;

Future<void> initDI() async {
  // Core / External
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseDatabase.instance);
  sl.registerLazySingleton(() => http.Client());


  // Services
  sl.registerLazySingleton(() => AuthStatusService(firebaseAuth: sl()));

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<IssueRepository>(
    () => IssueRepositoryImpl(database: sl()),
  );
  sl.registerLazySingleton<GeocodingRepository>(
    () => GeocodingRepositoryImpl(client: sl()),
  );


  // BLoCs
  // AuthBloc регистрируется как Factory, так как это стейт экрана (login/register)
  sl.registerFactory(() => AuthBloc(authRepository: sl()));
  
  // IssueBloc регистрируется как Factory для экрана детализации/создания
  sl.registerFactory(() => IssueBloc(
    issueRepository: sl(),
    geocodingRepository: sl(),
  ));
  
  // IssuesMapBloc регистрируется как Factory для экрана карты
  sl.registerFactory(() => IssuesMapBloc(issueRepository: sl()));

  sl.registerFactory(() => GeocodingCubit(geocodingRepository: sl()));
  
  // UserBloc регистрируется как LazySingleton, так как это глобальная сессия пользователя
  sl.registerLazySingleton(
    () => UserBloc(
      userRepository: sl(),
      authStatusService: sl(),
    ),
  );
}
