import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issue/domain/repository/issue_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:loved_gorod/features/issue/domain/repository/geocoding_repository.dart';

part 'issue_event.dart';
part 'issue_state.dart';

class IssueBloc extends Bloc<IssueEvent, IssueState> {
  final IssueRepository _issueRepository;
  final GeocodingRepository _geocodingRepository;

  IssueBloc({
    required IssueRepository issueRepository,
    required GeocodingRepository geocodingRepository,
  })  : _issueRepository = issueRepository,
        _geocodingRepository = geocodingRepository,
        super(IssueInitial()) {
    on<CreateIssue>(_onCreateIssue);
    on<VoteForIssue>(_onVoteForIssue);
  }

  Future<void> _onCreateIssue(
    CreateIssue event,
    Emitter<IssueState> emit,
  ) async {
    double? lat = event.latitude;
    double? lng = event.longitude;

    if (lat == null || lng == null) {
      final geocodingResult = await _geocodingRepository.getCoordinates(event.address);
      
      final foundPos = geocodingResult.fold(
        (failure) {
          emit(IssueActionError(message: failure.message));
          return null;
        },
        (pos) => pos,
      );

      // If geocodingResult was a failure, we already emitted and returned null.
      // We only need to handle the case where it was successful but returned no coordinates.
      if (foundPos == null) {
        if (geocodingResult.isRight()) {
          emit(IssueActionError(message: 'Не удалось найти такой адрес. Проверьте написание.'));
        }
        return;
      }
      
      lat = foundPos.latitude;
      lng = foundPos.longitude;
    }

    final newIssue = IssueEntity(
      id: const Uuid().v4(),
      title: event.title,
      description: event.description,
      address: event.address,
      imageUrl: event.imagePath,
      latitude: lat,
      longitude: lng,
      createdAt: DateTime.now(),
      status: IssueStatus.newIssue,
      authorId: event.authorId,
    );

    final result = await _issueRepository.createIssue(newIssue);
    result.fold(
      (failure) => emit(IssueActionError(message: failure.message)),
      (_) => emit(IssueActionSuccess()),
    );
  }

  Future<void> _onVoteForIssue(
    VoteForIssue event,
    Emitter<IssueState> emit,
  ) async {
    final result = await _issueRepository.voteForIssue(event.issueId, event.userId);
    result.fold(
      (failure) => emit(IssueActionError(message: failure.message)),
      (_) => emit(IssueActionSuccess()),
    );
  }

}
