import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/core/usecases/usecase.dart';
import 'package:flutter_clean_starter/features/poll/domain/entities/poll.dart';
import 'package:flutter_clean_starter/features/poll/domain/entities/poll_option.dart';
import 'package:flutter_clean_starter/features/poll/domain/usecases/add_poll_reply.dart';
import 'package:flutter_clean_starter/features/poll/domain/usecases/create_poll.dart';
import 'package:flutter_clean_starter/features/poll/domain/usecases/delete_poll.dart';
import 'package:flutter_clean_starter/features/poll/domain/usecases/submit_vote.dart';
import 'package:flutter_clean_starter/features/poll/domain/usecases/watch_polls.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_bloc.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_event.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_state.dart';

class _MockWatchPolls extends Mock implements WatchPolls {}

class _MockSubmitVote extends Mock implements SubmitVote {}

class _MockCreatePoll extends Mock implements CreatePoll {}

class _MockAddPollReply extends Mock implements AddPollReply {}

class _MockDeletePoll extends Mock implements DeletePoll {}

void main() {
  late _MockWatchPolls watchPolls;
  late _MockSubmitVote submitVote;
  late _MockCreatePoll createPoll;
  late _MockAddPollReply addPollReply;
  late _MockDeletePoll deletePoll;

  final initialPoll = Poll(
    id: 'poll_1',
    question: "Let's roll?",
    createdAt: DateTime(2026, 7, 14, 15, 20),
    options: const [
      PollOption(id: 'opt_0', title: 'Yes', votes: 0),
      PollOption(id: 'opt_1', title: 'No', votes: 0),
    ],
  );

  final votedPoll = initialPoll.copyWith(
    options: const [
      PollOption(id: 'opt_0', title: 'Yes', votes: 1),
      PollOption(id: 'opt_1', title: 'No', votes: 0),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SubmitVoteParams(pollId: 'p', optionIds: ['o']),
    );
    registerFallbackValue(
      const CreatePollParams(question: 'q', optionTitles: ['Yes', 'No']),
    );
    registerFallbackValue(
      const AddPollReplyParams(pollId: 'p', authorName: 'a', message: 'm'),
    );
    registerFallbackValue(const DeletePollParams(pollId: 'p'));
  });

  setUp(() {
    watchPolls = _MockWatchPolls();
    submitVote = _MockSubmitVote();
    createPoll = _MockCreatePoll();
    addPollReply = _MockAddPollReply();
    deletePoll = _MockDeletePoll();
  });

  PollBloc buildBloc() => PollBloc(
    watchPolls: watchPolls,
    submitVote: submitVote,
    createPoll: createPoll,
    addPollReply: addPollReply,
    deletePoll: deletePoll,
  );

  group('PollBloc', () {
    blocTest<PollBloc, PollState>(
      'emits loading then loaded when PollWatchStarted succeeds',
      build: () {
        when(() => watchPolls(any()))
            .thenAnswer((_) => Stream.value(Right([initialPoll])));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PollWatchStarted()),
      expect: () => [
        const PollState(status: PollStatus.loading),
        PollState(status: PollStatus.loaded, polls: [initialPoll]),
      ],
    );

    blocTest<PollBloc, PollState>(
      'emits loading then error when PollWatchStarted stream fails',
      build: () {
        when(() => watchPolls(any())).thenAnswer(
          (_) => Stream.value(const Left(ServerFailure('Connection failed'))),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const PollWatchStarted()),
      expect: () => [
        const PollState(status: PollStatus.loading),
        const PollState(
          status: PollStatus.error,
          errorMessage: 'Connection failed',
        ),
      ],
    );

    blocTest<PollBloc, PollState>(
      'selects option and submits vote updating poll and votedPollIds',
      build: () {
        when(() => submitVote(any())).thenAnswer((_) async => Right(votedPoll));
        return buildBloc();
      },
      seed: () => PollState(status: PollStatus.loaded, polls: [initialPoll]),
      act: (bloc) async {
        bloc
          ..add(
            const PollOptionToggled(
              pollId: 'poll_1',
              optionId: 'opt_0',
              allowMultiple: false,
            ),
          )
          ..add(const PollVoteSubmitted(pollId: 'poll_1'));
      },
      expect: () => [
        PollState(
          status: PollStatus.loaded,
          polls: [initialPoll],
          selectedOptionsByPoll: const {
            'poll_1': {'opt_0'},
          },
        ),
        PollState(
          status: PollStatus.loaded,
          polls: [initialPoll],
          selectedOptionsByPoll: const {
            'poll_1': {'opt_0'},
          },
          submittingPollId: 'poll_1',
        ),
        PollState(
          status: PollStatus.loaded,
          polls: [votedPoll],
          selectedOptionsByPoll: const {},
          votedPollIds: const {'poll_1'},
        ),
      ],
    );

    blocTest<PollBloc, PollState>(
      'creates new poll and increments pollCreatedCount',
      build: () {
        when(() => createPoll(any()))
            .thenAnswer((_) async => Right(initialPoll));
        return buildBloc();
      },
      seed: () => const PollState(status: PollStatus.loaded, polls: []),
      act: (bloc) => bloc.add(
        const PollCreated(question: "Let's roll?", optionTitles: ['Yes', 'No']),
      ),
      expect: () => [
        const PollState(status: PollStatus.loaded, isCreatingPoll: true),
        PollState(
          status: PollStatus.loaded,
          polls: [initialPoll],
          isCreatingPoll: false,
          pollCreatedCount: 1,
        ),
      ],
    );
  });
}
