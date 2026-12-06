import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/poll.dart';
import '../../domain/repositories/poll_repository.dart';
import '../datasources/poll_remote_data_source.dart';
import '../models/poll_model.dart';

/// Repository implementation translating [PollRemoteDataSource] exceptions
/// into domain [Failure] values.
class PollRepositoryImpl implements PollRepository {
  const PollRepositoryImpl({required this.remoteDataSource});

  final PollRemoteDataSource remoteDataSource;

  @override
  Stream<Either<Failure, List<Poll>>> watchPolls() {
    return remoteDataSource.watchPolls().transform(
      StreamTransformer<
        List<PollModel>,
        Either<Failure, List<Poll>>
      >.fromHandlers(
        handleData: (polls, sink) {
          sink.add(Right(polls));
        },
        handleError: (error, stackTrace, sink) {
          if (error is ServerException) {
            sink.add(Left(ServerFailure(error.message)));
          } else if (error is RealtimeException) {
            sink.add(Left(ServerFailure(error.message)));
          } else {
            sink.add(Left(ServerFailure(error.toString())));
          }
        },
      ),
    );
  }

  @override
  Future<Either<Failure, Poll>> submitVote({
    required String pollId,
    required List<String> optionIds,
  }) async {
    try {
      final updatedPoll = await remoteDataSource.submitVote(
        pollId: pollId,
        optionIds: optionIds,
      );
      return Right(updatedPoll);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on RealtimeException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Poll>> createPoll({
    required String question,
    String? details,
    required List<String> optionTitles,
    required bool allowMultiple,
    String authorName = 'Rehan javed.',
  }) async {
    try {
      final poll = await remoteDataSource.createPoll(
        question: question,
        details: details,
        optionTitles: optionTitles,
        allowMultiple: allowMultiple,
        authorName: authorName,
      );
      return Right(poll);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on RealtimeException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Poll>> addReply({
    required String pollId,
    required String authorName,
    required String message,
  }) async {
    try {
      final poll = await remoteDataSource.addReply(
        pollId: pollId,
        authorName: authorName,
        message: message,
      );
      return Right(poll);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on RealtimeException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deletePoll({required String pollId}) async {
    try {
      await remoteDataSource.deletePoll(pollId: pollId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on RealtimeException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
