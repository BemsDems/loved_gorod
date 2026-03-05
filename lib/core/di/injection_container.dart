import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:loved_gorod/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:loved_gorod/features/auth/data/repository/auth_repository_impl.dart';
import 'package:loved_gorod/features/auth/domain/repository/auth_repository.dart';
import 'package:loved_gorod/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:loved_gorod/features/issues_map/data/datasources/issue_remote_data_source.dart';
import 'package:loved_gorod/features/issues_map/data/repository/issue_repository_impl.dart';
import 'package:loved_gorod/features/issues_map/domain/repository/issue_repository.dart';
import 'package:loved_gorod/features/user/data/datasources/user_remote_data_source.dart';
import 'package:loved_gorod/features/user/data/repository/user_repository_impl.dart';
import 'package:loved_gorod/features/user/domain/repository/user_repository.dart';
import 'package:loved_gorod/features/user/presentation/bloc/user_bloc.dart';
import 'package:loved_gorod/shared/services/auth_status_service.dart';

final sl = GetIt.instance;

Future<void> initDI() async {
  // --- External ---
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);

  // --- Services ---
  sl.registerLazySingleton<AuthStatusService>(
    () => AuthStatusService(firebaseAuth: sl()),
  );

  // --- Auth: Data ---
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(firebaseAuth: sl()),
  );

  // --- Auth: Repository (login, register) ---
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dataSource: sl()),
  );

  // --- Auth: BLoC (формы входа/регистрации) ---
  // Factory: каждый auth-экран получает свежий экземпляр.
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: sl()),
  );

  // --- User: Data ---
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSource(firebaseAuth: sl()),
  );

  // --- User: Repository (getUser, logout) ---
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(dataSource: sl()),
  );

  // --- User: BLoC (глобальное состояние сессии) ---
  sl.registerLazySingleton<UserBloc>(
    () => UserBloc(
      userRepository: sl(),
      authStatusService: sl(),
    ),
  );

  // --- Issues Map: Data ---
  sl.registerLazySingleton<IssueRemoteDataSource>(
    () => IssueRemoteDataSource(firestore: sl()),
  );

  // --- Issues Map: Repository ---
  sl.registerLazySingleton<IssueRepository>(
    () => IssueRepositoryImpl(dataSource: sl()),
  );
}
