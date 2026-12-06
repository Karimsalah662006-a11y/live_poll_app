import 'package:equatable/equatable.dart';

import '../../domain/entities/poll.dart';

/// Filter pills displayed under the squad search bar.
enum SquadFilterCategory { all, functions, images, urls }

/// Base class for all [PollBloc] events.
sealed class PollEvent extends Equatable {
  const PollEvent();

  @override
  List<Object?> get props => [];
}

/// Starts or restarts watching the real-time stream of polls.
final class PollWatchStarted extends PollEvent {
  const PollWatchStarted();
}

/// Toggles an option selection locally on a poll card before submitting.
final class PollOptionToggled extends PollEvent {
  const PollOptionToggled({
    required this.pollId,
    required this.optionId,
    required this.allowMultiple,
  });

  final String pollId;
  final String optionId;
  final bool allowMultiple;

  @override
  List<Object?> get props => [pollId, optionId, allowMultiple];
}

/// Submits the currently selected option(s) (or explicit [optionIds]) for [pollId].
final class PollVoteSubmitted extends PollEvent {
  const PollVoteSubmitted({required this.pollId, this.optionIds});

  final String pollId;
  final List<String>? optionIds;

  @override
  List<Object?> get props => [pollId, optionIds];
}

/// Creates and publishes a new poll card.
final class PollCreated extends PollEvent {
  const PollCreated({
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

/// Appends a reply message to a poll card.
final class PollReplyAdded extends PollEvent {
  const PollReplyAdded({
    required this.pollId,
    required this.message,
    this.authorName = 'Squad Member',
  });

  final String pollId;
  final String message;
  final String authorName;

  @override
  List<Object?> get props => [pollId, message, authorName];
}

/// Deletes a poll card by [pollId].
final class PollDeleted extends PollEvent {
  const PollDeleted({required this.pollId});

  final String pollId;

  @override
  List<Object?> get props => [pollId];
}

/// Updates the search bar query on the squad feed.
final class PollSearchChanged extends PollEvent {
  const PollSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Selects or toggles a squad filter chip.
final class PollCategoryChanged extends PollEvent {
  const PollCategoryChanged(this.category);

  final SquadFilterCategory category;

  @override
  List<Object?> get props => [category];
}

/// Clears any transient action error banner/snackbar message.
final class PollActionFeedbackCleared extends PollEvent {
  const PollActionFeedbackCleared();
}

/// Internal event emitted when the Firestore stream yields updated polls.
final class PollsStreamUpdated extends PollEvent {
  const PollsStreamUpdated(this.polls);

  final List<Poll> polls;

  @override
  List<Object?> get props => [polls];
}

/// Internal event emitted when the Firestore stream yields an error.
final class PollsStreamFailed extends PollEvent {
  const PollsStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
