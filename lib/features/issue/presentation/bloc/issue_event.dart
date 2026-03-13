part of 'issue_bloc.dart';

sealed class IssueEvent {}

/// Создание нового обращения.
class CreateIssue extends IssueEvent {
  final String title;
  final String description;
  final String address;
  final String? imagePath;
  final String authorId;
  final double? latitude;
  final double? longitude;

  CreateIssue({
    required this.title,
    required this.description,
    required this.address,
    this.imagePath,
    required this.authorId,
    this.latitude,
    this.longitude,
  });
}

class VoteForIssue extends IssueEvent {
  final String issueId;
  final String userId;
  VoteForIssue({required this.issueId, required this.userId});
}
