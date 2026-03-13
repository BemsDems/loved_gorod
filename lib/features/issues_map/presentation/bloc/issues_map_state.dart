part of 'issues_map_bloc.dart';

sealed class IssuesMapState {}

class IssuesMapInitial extends IssuesMapState {}

class IssuesMapLoading extends IssuesMapState {}

class IssuesMapLoaded extends IssuesMapState {
  final List<IssueEntity> issues;

  IssuesMapLoaded({required this.issues});
}

class IssuesMapError extends IssuesMapState {
  final String message;

  IssuesMapError({required this.message});
}
