import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll.dart';
import '../repositories/poll_repository.dart';

/// Submits one or more vote selections for a given poll.
class SubmitVote implements UseCase<Poll, SubmitVoteParams> {
  const SubmitVote(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, Poll>> call(SubmitVoteParams params) {
    return repository.submitVote(
      pollId: params.pollId,
      optionIds: params.optionIds,
    );
  }
}

/// Parameters required by [SubmitVote].
class SubmitVoteParams extends Equatable {
  const SubmitVoteParams({required this.pollId, required this.optionIds});

  final String pollId;
  final List<String> optionIds;

  @override
  List<Object?> get props => [pollId, optionIds];
}
