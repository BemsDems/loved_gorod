part of 'issue_bloc.dart';

sealed class IssueState {}

class IssueInitial extends IssueState {}

class IssueLoaded extends IssueState {
  final List<IssueEntity> issues;
  IssueLoaded({required this.issues});
}

/// Состояние одиночного действия (создание, голосование). Не затрагивает список.
class IssueActionSuccess extends IssueState {}

class IssueActionError extends IssueState {
  final String message;
  IssueActionError({required this.message});
}
