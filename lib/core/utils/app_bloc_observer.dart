import 'package:flutter_bloc/flutter_bloc.dart';

/// Глобальный наблюдатель за всеми BLoC в приложении.
/// Логирует события, изменения стейтов и ошибки для отладки.
class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    // ignore: avoid_print
    print('[BLoC][${bloc.runtimeType}] Event: $event');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    // ignore: avoid_print
    print(
      '[BLoC][${bloc.runtimeType}] '
      '${change.currentState.runtimeType} → '
      '${change.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    // ignore: avoid_print
    print('[BLoC][${bloc.runtimeType}] ❌ Error: $error\n$stackTrace');
    super.onError(bloc, error, stackTrace);
  }
}
