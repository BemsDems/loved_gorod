import 'package:firebase_database/firebase_database.dart';
import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/issue/data/mappers/issue_mapper.dart';
import 'package:loved_gorod/features/issue/data/models/issue_model.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issue/domain/repository/issue_repository.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

class IssueRepositoryImpl
    with FirebaseErrorMapper, SafeCallMixin
    implements IssueRepository {
  final FirebaseDatabase _database;

  IssueRepositoryImpl({required FirebaseDatabase database})
      : _database = database;

  @override
  Stream<Either<Failure, List<IssueEntity>>> watchIssues() {
    final stream = _database.ref('issues').onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null) return <IssueEntity>[];

      final map = Map<dynamic, dynamic>.from(data as Map);
      return map.entries.map((entry) {
        final json = Map<dynamic, dynamic>.from(entry.value as Map);
        return IssueModel.fromJson(entry.key as String, json).toEntity();
      }).toList();
    });

    return safeCallStream(stream);
  }

  @override
  Future<Either<Failure, Unit>> createIssue(IssueEntity issue) =>
      safeCall(() async {
        final newRef = _database.ref('issues').push();
        final model = IssueModel(
          id: newRef.key!,
          title: issue.title,
          description: issue.description,
          address: issue.address,
          imageUrl: issue.imageUrl,
          latitude: issue.latitude,
          longitude: issue.longitude,
          createdAt: issue.createdAt.millisecondsSinceEpoch,
          status: issue.status.name,
          voters: issue.voters,
          authorId: issue.authorId,
        );
        await newRef.set(model.toJson());
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> voteForIssue(String issueId, String userId) =>
      safeCall(() async {
        final ref = _database.ref('issues/$issueId/voters');
        await ref.runTransaction((currentData) {
          if (currentData == null) {
            return Transaction.success({userId: true});
          }

          final Map<dynamic, dynamic> voters =
              Map<dynamic, dynamic>.from(currentData as Map);

          if (voters.containsKey(userId)) {
            voters.remove(userId);
          } else {
            voters[userId] = true;
          }

          return Transaction.success(voters);
        });
        return unit;
      });
}
