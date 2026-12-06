import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/poll.dart';
import '../../domain/repositories/poll_repositories.dart';
import '../datasources/poll_remote_data_source.dart';

class PollRepositoryImpl implements PollRepositories {
  final PollRemoteDataSource remoteDataSource;

  const PollRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<Either<Failure, List<Poll>>> getPolls() {
    return remoteDataSource
        .watchPolls()
        .map<Either<Failure, List<Poll>>>((polls) => Right(polls))
        .handleError((Object error) {
          if (error is ServerException) {
            return Left(ServerFailure(error.message));
          }
          return Left(ServerFailure(error.toString()));
        });
  }

  @override
  Future<Either<Failure, Poll>> submitVote({
    required String pollId,
    required String optionId,
  }) async {
    try {
      final updatedPoll = await remoteDataSource.submitVote(
        pollId: pollId,
        optionId: optionId,
      );
      return Right(updatedPoll);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
