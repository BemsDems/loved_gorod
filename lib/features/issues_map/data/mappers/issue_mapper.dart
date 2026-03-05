import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:loved_gorod/features/issues_map/data/models/issue_model.dart';
import 'package:loved_gorod/features/issues_map/domain/entity/issue_entity.dart';

/// Маппинг Firestore DocumentSnapshot → IssueModel.
extension DocumentSnapshotMapper on DocumentSnapshot {
  IssueModel toIssueModel() {
    final data = this.data() as Map<String, dynamic>;
    return IssueModel(
      id: id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      lat: (data['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (data['lng'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? 'open',
    );
  }
}

/// Маппинг IssueModel → IssueEntity и сериализация для Firestore.
extension IssueModelMapper on IssueModel {
  IssueEntity toEntity() => IssueEntity(
        id: id,
        title: title,
        description: description,
        lat: lat,
        lng: lng,
        status: status,
      );

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'description': description,
        'lat': lat,
        'lng': lng,
        'status': status,
      };
}
