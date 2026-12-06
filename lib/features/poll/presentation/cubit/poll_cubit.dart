import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/poll.dart';
import '../../domain/repositories/poll_repositories.dart';
import 'poll_state.dart';

class PollCubit extends Cubit<PollState> {
  final PollRepositories repository;
  StreamSubscription<Either<Failure, List<Poll>>>? _pollsSubscription;

  PollCubit({required this.repository}) : super(const PollState());

  void watchPolls() {
    emit(state.copyWith(status: PollStatus.loading, clearError: true));
    _pollsSubscription?.cancel();

    _pollsSubscription = repository.getPolls().listen((either) {
      either.fold(
        (Failure failure) {
          emit(
            state.copyWith(
              status: PollStatus.error,
              errorMessage: failure.message,
            ),
          );
        },
        (List<Poll> polls) {
          emit(
            state.copyWith(
              status: PollStatus.loaded,
              polls: polls,
              clearError: true,
            ),
          );
        },
      );
    });
  }

  Future<void> submitVote({
    required String pollId,
    required String optionId,
  }) async {
    emit(state.copyWith(submittingOptionId: optionId, clearError: true));

    final result = await repository.submitVote(
      pollId: pollId,
      optionId: optionId,
    );

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            errorMessage: failure.message,
            clearSubmittingOption: true,
          ),
        );
      },
      (Poll updatedPoll) {
        final updatedList = state.polls.map((poll) {
          return poll.id == updatedPoll.id ? updatedPoll : poll;
        }).toList();

        emit(
          state.copyWith(
            status: PollStatus.loaded,
            polls: updatedList,
            clearSubmittingOption: true,
            clearError: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _pollsSubscription?.cancel();
    return super.close();
  }
}
