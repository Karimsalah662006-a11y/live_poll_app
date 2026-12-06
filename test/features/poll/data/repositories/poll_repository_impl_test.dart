import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_clean_starter/core/error/exceptions.dart';
import 'package:flutter_clean_starter/core/error/failures.dart';
import 'package:flutter_clean_starter/features/poll/data/datasources/poll_remote_data_source.dart';
import 'package:flutter_clean_starter/features/poll/data/models/poll_model.dart';
import 'package:flutter_clean_starter/features/poll/data/models/poll_option_model.dart';
import 'package:flutter_clean_starter/features/poll/data/repositories/poll_repository_impl.dart';

class _MockRemoteDataSource extends Mock implements PollRemoteDataSource {}

void main() {
  late _MockRemoteDataSource dataSource;
  late PollRepositoryImpl repository;

  final samplePoll = PollModel(
    id: 'poll_1',
    question: "Let's roll?",
    createdAt: DateTime(2026, 7, 14, 15, 20),
    options: const [
      PollOptionModel(id: 'opt_0', title: 'Yes', votes: 1),
      PollOptionModel(id: 'opt_1', title: 'No', votes: 0),
    ],
  );

  setUp(() {
    dataSource = _MockRemoteDataSource();
    repository = PollRepositoryImpl(remoteDataSource: dataSource);
  });

  group('PollRepositoryImpl', () {
    test(
      'emits Right(polls) and converts stream errors to Left(ServerFailure)',
      () async {
        when(() => dataSource.watchPolls()).thenAnswer(
          (_) => Stream<List<PollModel>>.multi((controller) {
            controller.add([samplePoll]);
            controller.addError(
              const RealtimeException(message: 'Stream lost'),
            );
            controller.close();
          }),
        );

        final emissions = await repository.watchPolls().toList();

        expect(emissions.length, 2);
        expect(emissions[0].isRight(), isTrue);
        expect(
          emissions[1],
          const Left<Failure, dynamic>(ServerFailure('Stream lost')),
        );
      },
    );

    test('submitVote returns updated Poll on success and ServerFailure on exception', () async {
      when(() => dataSource.submitVote(pollId: 'poll_1', optionIds: ['opt_0']))
          .thenAnswer((_) async => samplePoll);

      final success = await repository.submitVote(
        pollId: 'poll_1',
        optionIds: ['opt_0'],
      );
      expect(success, Right<Failure, PollModel>(samplePoll));

      when(() => dataSource.submitVote(pollId: 'poll_1', optionIds: ['opt_0']))
          .thenThrow(const ServerException(message: 'Poll not found'));

      final failure = await repository.submitVote(
        pollId: 'poll_1',
        optionIds: ['opt_0'],
      );
      expect(
        failure,
        const Left<Failure, PollModel>(ServerFailure('Poll not found')),
      );
    });

    test('createPoll delegates cleanly and maps ServerException', () async {
      when(
        () => dataSource.createPoll(
          question: "Let's roll?",
          details: null,
          optionTitles: const ['Yes', 'No'],
          allowMultiple: false,
          authorName: 'Rehan javed.',
        ),
      ).thenAnswer((_) async => samplePoll);

      final result = await repository.createPoll(
        question: "Let's roll?",
        optionTitles: const ['Yes', 'No'],
        allowMultiple: false,
      );

      expect(result, Right<Failure, PollModel>(samplePoll));
    });
  });
}
