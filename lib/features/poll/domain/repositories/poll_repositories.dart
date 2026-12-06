import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/poll.dart';

abstract class PollRepositories {
  Stream<Either<Failure, List<Poll>>> getPolls();
  Future<Either<Failure, Poll>> submitVote({
    required String pollId,
    required String optionId,
  });
}