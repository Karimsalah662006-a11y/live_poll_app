import 'package:dartz/dartz.dart';
import'../../../../core/error/failures.dart';
import '../entities//poll.dart';
import '../repositories//poll_repositories.dart';

class SubmitVote {
  final PollRepositories repositories;
  const SubmitVote(this.repositories);
  Future<Either<Failure , Poll>> call({
    required String pollId,
    required String optionId,
  }){
    return repositories.submitVote(pollId: pollId, optionId: optionId);
  }
}