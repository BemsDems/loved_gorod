import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/features/issues_map/domain/entity/issue_entity.dart';

abstract interface class IssueRepository {
  Future<Either<Failure, List<IssueEntity>>> getIssues();
  Future<Either<Failure, IssueEntity>> createIssue(IssueEntity issue);
}
