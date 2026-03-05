import 'package:fpdart/fpdart.dart';
import 'package:loved_gorod/core/error/failure.dart';
import 'package:loved_gorod/core/network/safe_call_mixin.dart';
import 'package:loved_gorod/features/issues_map/data/datasources/issue_remote_data_source.dart';
import 'package:loved_gorod/features/issues_map/data/mappers/issue_mapper.dart';
import 'package:loved_gorod/features/issues_map/domain/entity/issue_entity.dart';
import 'package:loved_gorod/features/issues_map/domain/repository/issue_repository.dart';
import 'package:loved_gorod/shared/mappers/firebase_error_mapper.dart';

class IssueRepositoryImpl
    with SafeCallMixin, FirebaseErrorMapper
    implements IssueRepository {
  final IssueRemoteDataSource _dataSource;

  IssueRepositoryImpl({required IssueRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, List<IssueEntity>>> getIssues() {
    return safeCall(() async {
      final models = await _dataSource.fetchIssues();
      return models.map((model) => model.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, IssueEntity>> createIssue(IssueEntity issue) {
    return safeCall(() async {
      final model = await _dataSource.createIssue(issue);
      return model.toEntity();
    });
  }
}
