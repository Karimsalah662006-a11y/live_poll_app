import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll.dart';
import '../repositories/poll_repository.dart';

/// Creates and publishes a new poll into the squad feed.
class CreatePoll implements UseCase<Poll, CreatePollParams> {
  const CreatePoll(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, Poll>> call(CreatePollParams params) {
    return repository.createPoll(
      question: params.question,
      details: params.details,
      optionTitles: params.optionTitles,
      allowMultiple: params.allowMultiple,
      authorName: params.authorName,
    );
  }
}

/// Parameters required by [CreatePoll].
class CreatePollParams extends Equatable {
  const CreatePollParams({
    required this.question,
    required this.optionTitles,
    this.details,
    this.allowMultiple = false,
    this.authorName = 'Rehan javed.',
  });

  final String question;
  final String? details;
  final List<String> optionTitles;
  final bool allowMultiple;
  final String authorName;

  @override
  List<Object?> get props => [
    question,
    details,
    optionTitles,
    allowMultiple,
    authorName,
  ];
}
