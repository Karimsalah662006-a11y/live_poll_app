import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

/// Deletes a poll card by its identifier.
class DeletePoll implements UseCase<void, DeletePollParams> {
  const DeletePoll(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, void>> call(DeletePollParams params) {
    return repository.deletePoll(pollId: params.pollId);
  }
}

/// Parameters required by [DeletePoll].
class DeletePollParams extends Equatable {
  const DeletePollParams({required this.pollId});

  final String pollId;

  @override
  List<Object?> get props => [pollId];
}
