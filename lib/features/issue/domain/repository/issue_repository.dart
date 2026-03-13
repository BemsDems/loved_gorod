import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/issue/domain/entity/issue_entity.dart';

/// Контракт репозитория обращений.
abstract interface class IssueRepository {
  /// Возвращает живой стрим со списком обращений из Firebase.
  Stream<Either<Failure, List<IssueEntity>>> watchIssues();

  /// Создаёт новое обращение в Firebase.
  Future<Either<Failure, Unit>> createIssue(IssueEntity issue);

  /// Голосует за обращение (инкремент votes).
  Future<Either<Failure, Unit>> voteForIssue(String issueId, String userId);
}
