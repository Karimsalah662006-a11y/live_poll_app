import 'package:bloc_test/bloc_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:flutter_clean_starter/core/theme/app_theme.dart';
import 'package:flutter_clean_starter/features/poll/domain/entities/poll.dart';
import 'package:flutter_clean_starter/features/poll/domain/entities/poll_option.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_bloc.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_event.dart';
import 'package:flutter_clean_starter/features/poll/presentation/bloc/poll_state.dart';
import 'package:flutter_clean_starter/features/poll/presentation/pages/create_vote_page.dart';
import 'package:flutter_clean_starter/features/poll/presentation/pages/echomeet_squad_page.dart';
import 'package:flutter_clean_starter/features/poll/presentation/widgets/squad_feed_states.dart';

class _MockPollBloc extends MockBloc<PollEvent, PollState>
    implements PollBloc {}

void main() {
  late _MockPollBloc pollBloc;

  final pollWithVote = Poll(
    id: 'poll_1',
    question: "Let's roll?",
    createdAt: DateTime(2026, 7, 4, 15, 20),
    options: const [
      PollOption(id: 'opt_0', title: 'Yes', votes: 1),
      PollOption(id: 'opt_1', title: 'No', votes: 0),
    ],
  );

  setUpAll(() {
    registerFallbackValue(const PollWatchStarted());
  });

  setUp(() {
    pollBloc = _MockPollBloc();
    when(() => pollBloc.close()).thenAnswer((_) async {});
  });

  Widget wrap(Widget child, {Size size = const Size(390, 844)}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider<PollBloc>.value(value: pollBloc, child: child),
      ),
    );
  }

  group('EchomeetSquadPage states & UI', () {
    testWidgets('shows loading shimmer when status is loading', (tester) async {
      when(() => pollBloc.state)
          .thenReturn(const PollState(status: PollStatus.loading));

      await tester.pumpWidget(wrap(const EchomeetSquadPage()));

      expect(find.byType(PollFeedShimmer), findsOneWidget);
    });

    testWidgets('shows error view and dispatches retry on tap', (tester) async {
      when(() => pollBloc.state).thenReturn(
        const PollState(status: PollStatus.error, errorMessage: 'Offline'),
      );

      await tester.pumpWidget(wrap(const EchomeetSquadPage()));

      expect(find.text('Unable to load live polls'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      verify(() => pollBloc.add(const PollWatchStarted())).called(1);
    });

    testWidgets('shows intentional empty state when no polls exist', (
      tester,
    ) async {
      when(() => pollBloc.state)
          .thenReturn(const PollState(status: PollStatus.loaded, polls: []));

      await tester.pumpWidget(wrap(const EchomeetSquadPage()));

      expect(find.text('No votes yet'), findsOneWidget);
      expect(find.text('Set up a new vote'), findsOneWidget);
    });

    testWidgets(
      'renders voted results, 100%, feedback banner, and desktop rail',
      (tester) async {
        when(() => pollBloc.state).thenReturn(
          PollState(
            status: PollStatus.loaded,
            polls: [pollWithVote],
            votedPollIds: const {'poll_1'},
          ),
        );

        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PollBloc>.value(
              value: pollBloc,
              child: const EchomeetSquadPage(),
            ),
          ),
        );

        expect(find.text('Results'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(
          find.text('Your feedback has been transmitted to the app.'),
          findsOneWidget,
        );
        expect(find.text('1 result has come in'), findsOneWidget);
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.text('Squad Overview'), findsOneWidget);
      },
    );
  });

  group('CreateVotePage & CardOverviewPage flow', () {
    testWidgets(
      'enables Overview after filling question and applying preset, then opens Card overview',
      (tester) async {
        when(() => pollBloc.state).thenReturn(const PollState());

        await tester.pumpWidget(wrap(const CreateVotePage()));

        final overviewButtonFinder = find.widgetWithText(
          FilledButton,
          'Overview',
        );
        expect(
          tester.widget<FilledButton>(overviewButtonFinder).onPressed,
          isNull,
        );

        await tester.enterText(find.byType(TextField).first, "Let's roll?");
        await tester.tap(find.text('Select all'));
        await tester.pump();

        expect(
          tester.widget<FilledButton>(overviewButtonFinder).onPressed,
          isNotNull,
        );

        await tester.tap(overviewButtonFinder);
        await tester.pumpAndSettle();

        expect(find.text('Card overview'), findsOneWidget);
        expect(
          find.text("Here's an overview of the card you'll be sending."),
          findsOneWidget,
        );
        expect(find.text("Let's roll?"), findsOneWidget);
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Send'), findsOneWidget);
      },
    );
  });
}
