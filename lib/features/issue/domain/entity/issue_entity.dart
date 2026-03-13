import 'package:equatable/equatable.dart';

enum IssueStatus { newIssue, inProgress, resolved }

/// Доменная сущность обращения.
class IssueEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String address;
  final String? imageUrl;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final IssueStatus status;
  final List<String> voters;
  final String authorId;

  const IssueEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.status = IssueStatus.newIssue,
    this.voters = const [],
    required this.authorId,
  });

  IssueEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? address,
    String? imageUrl,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    IssueStatus? status,
    List<String>? voters,
    String? authorId,
  }) {
    return IssueEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      voters: voters ?? this.voters,
      authorId: authorId ?? this.authorId,
    );
  }

  int get votes => voters.length;

  @override
  List<Object?> get props => [id, title, status, voters];
}
