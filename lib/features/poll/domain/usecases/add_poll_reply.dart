import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll.dart';
import '../repositories/poll_repository.dart';

/// Adds a text reply to an existing poll card.
class AddPollReply implements UseCase<Poll, AddPollReplyParams> {
  const AddPollReply(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, Poll>> call(AddPollReplyParams params) {
    return repository.addReply(
      pollId: params.pollId,
      authorName: params.authorName,
      message: params.message,
    );
  }
}

/// Parameters required by [AddPollReply].
class AddPollReplyParams extends Equatable {
  const AddPollReplyParams({
    required this.pollId,
    required this.authorName,
    required this.message,
  });

  final String pollId;
  final String authorName;
  final String message;

  @override
  List<Object?> get props => [pollId, authorName, message];
}
