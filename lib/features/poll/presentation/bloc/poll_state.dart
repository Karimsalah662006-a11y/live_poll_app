import 'package:equatable/equatable.dart';

import '../../domain/entities/poll.dart';
import 'poll_event.dart';

/// Lifecycle status for the squad poll feed.
enum PollStatus { initial, loading, loaded, error }

/// Immutable state managed by [PollBloc].
class PollState extends Equatable {
  const PollState({
    this.status = PollStatus.initial,
    this.polls = const [],
    this.searchQuery = '',
    this.activeCategory = SquadFilterCategory.all,
    this.selectedOptionsByPoll = const {},
    this.votedPollIds = const {},
    this.submittingPollId,
    this.isCreatingPoll = false,
    this.pollCreatedCount = 0,
    this.errorMessage,
    this.actionErrorMessage,
  });

  final PollStatus status;
  final List<Poll> polls;
  final String searchQuery;
  final SquadFilterCategory activeCategory;
  final Map<String, Set<String>> selectedOptionsByPoll;
  final Set<String> votedPollIds;
  final String? submittingPollId;
  final bool isCreatingPoll;
  final int pollCreatedCount;
  final String? errorMessage;
  final String? actionErrorMessage;

  /// Returns [polls] filtered by the current [searchQuery].
  List<Poll> get filteredPolls {
    final trimmed = searchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return polls;
    return polls.where((poll) {
      if (poll.question.toLowerCase().contains(trimmed)) return true;
      if ((poll.details ?? '').toLowerCase().contains(trimmed)) return true;
      if (poll.authorName.toLowerCase().contains(trimmed)) return true;
      return poll.options.any(
        (opt) => opt.title.toLowerCase().contains(trimmed),
      );
    }).toList();
  }

  /// Currently selected option IDs for [pollId].
  Set<String> selectedOptionsFor(String pollId) {
    return selectedOptionsByPoll[pollId] ?? const {};
  }

  /// Whether the user has already transmitted feedback for [pollId].
  bool hasVotedOn(String pollId) => votedPollIds.contains(pollId);

  PollState copyWith({
    PollStatus? status,
    List<Poll>? polls,
    String? searchQuery,
    SquadFilterCategory? activeCategory,
    Map<String, Set<String>>? selectedOptionsByPoll,
    Set<String>? votedPollIds,
    String? submittingPollId,
    bool clearSubmittingPoll = false,
    bool? isCreatingPoll,
    int? pollCreatedCount,
    String? errorMessage,
    bool clearError = false,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return PollState(
      status: status ?? this.status,
      polls: polls ?? this.polls,
      searchQuery: searchQuery ?? this.searchQuery,
      activeCategory: activeCategory ?? this.activeCategory,
      selectedOptionsByPoll:
          selectedOptionsByPoll ?? this.selectedOptionsByPoll,
      votedPollIds: votedPollIds ?? this.votedPollIds,
      submittingPollId: clearSubmittingPoll
          ? null
          : (submittingPollId ?? this.submittingPollId),
      isCreatingPoll: isCreatingPoll ?? this.isCreatingPoll,
      pollCreatedCount: pollCreatedCount ?? this.pollCreatedCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionErrorMessage: clearActionError
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    polls,
    searchQuery,
    activeCategory,
    selectedOptionsByPoll,
    votedPollIds,
    submittingPollId,
    isCreatingPoll,
    pollCreatedCount,
    errorMessage,
    actionErrorMessage,
  ];
}
