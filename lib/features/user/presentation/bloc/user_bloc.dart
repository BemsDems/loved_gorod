import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loved_gorod/shared/services/auth_status_service.dart';
import 'package:loved_gorod/features/user/domain/entity/user_entity.dart';
import 'package:loved_gorod/features/user/domain/repository/user_repository.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _userRepository;
  final AuthStatusService _authStatusService;
  late final StreamSubscription<void> _unauthorizedSubscription;

  UserBloc({
    required UserRepository userRepository,
    required AuthStatusService authStatusService,
  })  : _userRepository = userRepository,
        _authStatusService = authStatusService,
        super(UserInitial()) {
    on<Initialize>(_onInitialize);
    on<Logout>(_onLogout);

    // Предохранитель: принудительный выход при потере авторизации со стороны Firebase.
    _unauthorizedSubscription =
        _authStatusService.unauthorizedStream.listen((_) {
      if (state is UserAuthenticated) {
        add(Logout());
      }
    });
  }

  Future<void> _onInitialize(
    Initialize event,
    Emitter<UserState> emit,
  ) async {
    final result = await _userRepository.getUser();

    result.fold(
      (failure) => emit(UserUnauthenticated()),
      (user) => user != null
          ? emit(UserAuthenticated(user: user))
          : emit(UserUnauthenticated()),
    );
  }

  Future<void> _onLogout(Logout event, Emitter<UserState> emit) async {
    await _userRepository.logout();
    add(Initialize()); // Обновить сессию (вернет UserUnauthenticated)
  }

  @override
  Future<void> close() {
    _unauthorizedSubscription.cancel();
    return super.close();
  }
}

