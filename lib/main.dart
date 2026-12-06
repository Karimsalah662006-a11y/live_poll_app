import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart' as di;
import 'core/theme/app_theme.dart';
import 'features/poll/presentation/bloc/poll_bloc.dart';
import 'features/poll/presentation/bloc/poll_event.dart';
import 'features/poll/presentation/pages/echomeet_squad_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await di.init();
  runApp(const LivePollApp());
}

/// Root widget configuring Material 3 themes and the Echomeet Squad poll feed.
class LivePollApp extends StatelessWidget {
  const LivePollApp({super.key, this.pollBloc});

  /// Optional [PollBloc] override for widget testing.
  final PollBloc? pollBloc;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Poll',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: BlocProvider<PollBloc>(
        create: (_) =>
            (pollBloc ?? di.sl<PollBloc>())..add(const PollWatchStarted()),
        child: const EchomeetSquadPage(),
      ),
    );
  }
}
