import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/poll.dart';
import '../../domain/usecases/add_poll_reply.dart';
import '../../domain/usecases/create_poll.dart';
import '../../domain/usecases/delete_poll.dart';
import '../../domain/usecases/submit_vote.dart';
import '../../domain/usecases/watch_polls.dart';
import 'poll_event.dart';
import 'poll_state.dart';

/// BLoC orchestrating live poll streaming, voting, creation, replies, and search.
class PollBloc extends Bloc<PollEvent, PollState> {
  PollBloc({
    required this.watchPolls,
    required this.submitVote,
    required this.createPoll,
    required this.addPollReply,
    required this.deletePoll,
  }) : super(const PollState()) {
    on<PollWatchStarted>(_onWatchStarted);
    on<PollsStreamUpdated>(_onStreamUpdated);
    on<PollsStreamFailed>(_onStreamFailed);
    on<PollOptionToggled>(_onOptionToggled);
    on<PollVoteSubmitted>(_onVoteSubmitted);
    on<PollCreated>(_onPollCreated);
    on<PollReplyAdded>(_onReplyAdded);
    on<PollDeleted>(_onPollDeleted);
    on<PollSearchChanged>(_onSearchChanged);
    on<PollCategoryChanged>(_onCategoryChanged);
    on<PollActionFeedbackCleared>(_onActionFeedbackCleared);
  }

  final WatchPolls watchPolls;
  final SubmitVote submitVote;
  final CreatePoll createPoll;
  final AddPollReply addPollReply;
  final DeletePoll deletePoll;

  StreamSubscription<Either<Failure, List<Poll>>>? _pollsSubscription;

  void _onWatchStarted(PollWatchStarted event, Emitter<PollState> emit) {
    emit(state.copyWith(status: PollStatus.loading, clearError: true));
    _pollsSubscription?.cancel();

    _pollsSubscription = watchPolls(const NoParams()).listen(
      (either) {
        either.fold(
          (failure) => add(PollsStreamFailed(failure.message)),
          (polls) => add(PollsStreamUpdated(polls)),
        );
      },
      onError: (Object error) {
        add(PollsStreamFailed(error.toString()));
      },
    );
  }

  void _onStreamUpdated(PollsStreamUpdated event, Emitter<PollState> emit) {
    emit(
      state.copyWith(
        status: PollStatus.loaded,
        polls: event.polls,
        clearError: true,
      ),
    );
  }

  void _onStreamFailed(PollsStreamFailed event, Emitter<PollState> emit) {
    emit(state.copyWith(status: PollStatus.error, errorMessage: event.message));
  }

  void _onOptionToggled(PollOptionToggled event, Emitter<PollState> emit) {
    final nextMap = Map<String, Set<String>>.from(state.selectedOptionsByPoll);
    final current = Set<String>.from(nextMap[event.pollId] ?? const {});

    if (event.allowMultiple) {
      if (current.contains(event.optionId)) {
        current.remove(event.optionId);
      } else {
        current.add(event.optionId);
      }
    } else {
      current
        ..clear()
        ..add(event.optionId);
    }

    nextMap[event.pollId] = current;
    emit(
      state.copyWith(selectedOptionsByPoll: nextMap, clearActionError: true),
    );
  }

  Future<void> _onVoteSubmitted(
    PollVoteSubmitted event,
    Emitter<PollState> emit,
  ) async {
    final chosenIds =
        event.optionIds ?? state.selectedOptionsFor(event.pollId).toList();
    if (chosenIds.isEmpty) {
      emit(
        state.copyWith(
          actionErrorMessage: 'Please select an option before submitting.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(submittingPollId: event.pollId, clearActionError: true),
    );

    final result = await submitVote(
      SubmitVoteParams(pollId: event.pollId, optionIds: chosenIds),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            clearSubmittingPoll: true,
            actionErrorMessage: failure.message,
          ),
        );
      },
      (updatedPoll) {
        final updatedList = _replacePoll(state.polls, updatedPoll);
        final nextVoted = Set<String>.from(state.votedPollIds)
          ..add(event.pollId);
        final nextSelected = Map<String, Set<String>>.from(
          state.selectedOptionsByPoll,
        )..remove(event.pollId);

        emit(
          state.copyWith(
            status: PollStatus.loaded,
            polls: updatedList,
            votedPollIds: nextVoted,
            selectedOptionsByPoll: nextSelected,
            clearSubmittingPoll: true,
            clearActionError: true,
          ),
        );
      },
    );
  }

  Future<void> _onPollCreated(
    PollCreated event,
    Emitter<PollState> emit,
  ) async {
    emit(state.copyWith(isCreatingPoll: true, clearActionError: true));

    final result = await createPoll(
      CreatePollParams(
        question: event.question,
        details: event.details,
        optionTitles: event.optionTitles,
        allowMultiple: event.allowMultiple,
        authorName: event.authorName,
      ),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isCreatingPoll: false,
            actionErrorMessage: failure.message,
          ),
        );
      },
      (newPoll) {
        final exists = state.polls.any((p) => p.id == newPoll.id);
        final updatedPolls = exists ? state.polls : [newPoll, ...state.polls];
        emit(
          state.copyWith(
            status: PollStatus.loaded,
            polls: updatedPolls,
            isCreatingPoll: false,
            pollCreatedCount: state.pollCreatedCount + 1,
            clearActionError: true,
          ),
        );
      },
    );
  }

  Future<void> _onReplyAdded(
    PollReplyAdded event,
    Emitter<PollState> emit,
  ) async {
    final trimmed = event.message.trim();
    if (trimmed.isEmpty) return;

    final result = await addPollReply(
      AddPollReplyParams(
        pollId: event.pollId,
        authorName: event.authorName,
        message: trimmed,
      ),
    );

    result.fold(
      (failure) {
        emit(state.copyWith(actionErrorMessage: failure.message));
      },
      (updatedPoll) {
        emit(
          state.copyWith(
            polls: _replacePoll(state.polls, updatedPoll),
            clearActionError: true,
          ),
        );
      },
    );
  }

  Future<void> _onPollDeleted(
    PollDeleted event,
    Emitter<PollState> emit,
  ) async {
    final result = await deletePoll(DeletePollParams(pollId: event.pollId));

    result.fold(
      (failure) {
        emit(state.copyWith(actionErrorMessage: failure.message));
      },
      (_) {
        final updated = state.polls.where((p) => p.id != event.pollId).toList();
        emit(state.copyWith(polls: updated, clearActionError: true));
      },
    );
  }

  void _onSearchChanged(PollSearchChanged event, Emitter<PollState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onCategoryChanged(PollCategoryChanged event, Emitter<PollState> emit) {
    final next = state.activeCategory == event.category
        ? SquadFilterCategory.all
        : event.category;
    emit(state.copyWith(activeCategory: next));
  }

  void _onActionFeedbackCleared(
    PollActionFeedbackCleared event,
    Emitter<PollState> emit,
  ) {
    emit(state.copyWith(clearActionError: true));
  }

  List<Poll> _replacePoll(List<Poll> source, Poll replacement) {
    return source
        .map((poll) => poll.id == replacement.id ? replacement : poll)
        .toList();
  }

  @override
  Future<void> close() {
    _pollsSubscription?.cancel();
    return super.close();
  }
}
