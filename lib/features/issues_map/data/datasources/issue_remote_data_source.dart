import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:loved_gorod/features/issues_map/data/mappers/issue_mapper.dart';
import 'package:loved_gorod/features/issues_map/data/models/issue_model.dart';
import 'package:loved_gorod/features/issues_map/domain/entity/issue_entity.dart';

/// Работает напрямую с Firestore SDK. Возвращает DTO (IssueModel).
/// ЗАПРЕЩЕНО: try-catch, Either. Исключения летят наверх к SafeCallMixin.
class IssueRemoteDataSource {
  final FirebaseFirestore _firestore;

  static const _issuesCollection = 'issues';

  IssueRemoteDataSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  Future<List<IssueModel>> fetchIssues() async {
    final snapshot = await _firestore.collection(_issuesCollection).get();
    return snapshot.docs.map((doc) => doc.toIssueModel()).toList();
  }

  Future<IssueModel> createIssue(IssueEntity issue) async {
    final model = IssueModel(
      id: '',
      title: issue.title,
      description: issue.description,
      lat: issue.lat,
      lng: issue.lng,
      status: issue.status,
    );
    final docRef = await _firestore
        .collection(_issuesCollection)
        .add(model.toFirestore());
    final snapshot = await docRef.get();
    return snapshot.toIssueModel();
  }
}
