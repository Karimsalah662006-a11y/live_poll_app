import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_clean_starter/core/di/injection_container.dart' as di;
import 'package:flutter_clean_starter/features/poll/domain/entities/poll.dart';
import 'package:flutter_clean_starter/features/poll/domain/entities/poll_option.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_bloc.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_event.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_state.dart';
import 'package:flutter_clean_starter/main.dart';

class _MockPollBloc extends MockBloc<PollEvent, PollState>
    implements PollBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(const PollWatchStarted());
  });

  setUp(() async {
    await di.sl.reset();
    await di.init();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  testWidgets('LivePollApp renders Echomeet squad feed with DI initialized', (
    tester,
  ) async {
    final mockBloc = _MockPollBloc();
    final samplePoll = Poll(
      id: 'poll_1',
      question: "Let's roll?",
      createdAt: DateTime(2026, 7, 14, 15, 20),
      options: const [
        PollOption(id: 'opt_0', title: 'Yes', votes: 0),
        PollOption(id: 'opt_1', title: 'No', votes: 0),
      ],
    );

    when(() => mockBloc.state)
        .thenReturn(PollState(status: PollStatus.loaded, polls: [samplePoll]));
    when(() => mockBloc.close()).thenAnswer((_) async {});

    await tester.pumpWidget(LivePollApp(pollBloc: mockBloc));

    expect(find.text('Echomeet squad'), findsOneWidget);
    expect(find.text("Let's roll?"), findsOneWidget);
    expect(find.text('Responses'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Weekly meeting'), findsOneWidget);
  });
}
