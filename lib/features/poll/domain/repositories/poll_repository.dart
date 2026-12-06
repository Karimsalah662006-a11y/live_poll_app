import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/poll.dart';

/// Domain contract for managing live polls and real-time vote updates.
abstract class PollRepository {
  /// Streams real-time updates of all polls ordered by creation time.
  Stream<Either<Failure, List<Poll>>> watchPolls();

  /// Submits one or more selected [optionIds] for [pollId].
  Future<Either<Failure, Poll>> submitVote({
    required String pollId,
    required List<String> optionIds,
  });

  /// Creates and publishes a new poll.
  Future<Either<Failure, Poll>> createPoll({
    required String question,
    String? details,
    required List<String> optionTitles,
    required bool allowMultiple,
    String authorName = 'Rehan javed.',
  });

  /// Appends a reply message to [pollId].
  Future<Either<Failure, Poll>> addReply({
    required String pollId,
    required String authorName,
    required String message,
  });

  /// Deletes a poll by [pollId].
  Future<Either<Failure, void>> deletePoll({required String pollId});
}
