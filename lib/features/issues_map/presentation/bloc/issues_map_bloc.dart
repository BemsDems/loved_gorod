import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issue/domain/repository/issue_repository.dart';

part 'issues_map_event.dart';
part 'issues_map_state.dart';

class IssuesMapBloc extends Bloc<IssuesMapEvent, IssuesMapState> {
  final IssueRepository _issueRepository;

  IssuesMapBloc({required IssueRepository issueRepository})
      : _issueRepository = issueRepository,
        super(IssuesMapInitial()) {
    on<WatchIssuesMap>(_onWatchIssuesMap);
  }

  Future<void> _onWatchIssuesMap(
    WatchIssuesMap event,
    Emitter<IssuesMapState> emit,
  ) async {
    emit(IssuesMapLoading());

    await emit.forEach(
      _issueRepository.watchIssues(),
      onData: (result) => result.fold(
        (failure) => IssuesMapError(message: failure.message),
        (issues) => IssuesMapLoaded(issues: issues),
      ),
      onError: (error, stackTrace) => IssuesMapError(
        message: 'Ошибка при загрузке данных: $error',
      ),
    );
  }

}
