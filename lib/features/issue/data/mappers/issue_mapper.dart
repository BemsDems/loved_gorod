import 'package:loved_gorod/features/issue/data/models/issue_model.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';

extension IssueModelMapper on IssueModel {
  /// Конвертирует DTO [IssueModel] в доменную сущность [IssueEntity].
  IssueEntity toEntity() {
    return IssueEntity(
      id: id,
      title: title,
      description: description,
      address: address,
      imageUrl: imageUrl,
      latitude: latitude,
      longitude: longitude,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
      status: _mapStatus(status),
      voters: voters,
      authorId: authorId,
    );
  }

  IssueStatus _mapStatus(String s) {
    switch (s) {
      case 'inProgress':
        return IssueStatus.inProgress;
      case 'resolved':
        return IssueStatus.resolved;
      default:
        return IssueStatus.newIssue;
    }
  }
}
