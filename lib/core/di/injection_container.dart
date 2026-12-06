import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';

import '../../features/poll/data/datasources/poll_remote_data_source.dart';
import '../../features/poll/data/repositories/poll_repository_impl.dart';
import '../../features/poll/domain/repositories/poll_repository.dart';
import '../../features/poll/domain/usecases/add_poll_reply.dart';
import '../../features/poll/domain/usecases/create_poll.dart';
import '../../features/poll/domain/usecases/delete_poll.dart';
import '../../features/poll/domain/usecases/submit_vote.dart';
import '../../features/poll/domain/usecases/watch_polls.dart';
import '../../features/poll/presentation/bloc/poll_bloc.dart';
import '../network/dio_client.dart';

/// Global Service Locator instance shared across the application.
final GetIt sl = GetIt.instance;

/// Initializes all core services and feature dependency graphs.
///
/// Must be awaited in `main()` before `runApp(...)`.
Future<void> init({String baseUrl = '', FirebaseFirestore? firestore}) async {
  // ===========================================================================
  // Features — Poll
  // ===========================================================================
  if (!sl.isRegistered<PollBloc>()) {
    sl.registerFactory<PollBloc>(
      () => PollBloc(
        watchPolls: sl(),
        submitVote: sl(),
        createPoll: sl(),
        addPollReply: sl(),
        deletePoll: sl(),
      ),
    );
  }

  if (!sl.isRegistered<WatchPolls>()) {
    sl.registerLazySingleton<WatchPolls>(() => WatchPolls(sl()));
  }
  if (!sl.isRegistered<SubmitVote>()) {
    sl.registerLazySingleton<SubmitVote>(() => SubmitVote(sl()));
  }
  if (!sl.isRegistered<CreatePoll>()) {
    sl.registerLazySingleton<CreatePoll>(() => CreatePoll(sl()));
  }
  if (!sl.isRegistered<AddPollReply>()) {
    sl.registerLazySingleton<AddPollReply>(() => AddPollReply(sl()));
  }
  if (!sl.isRegistered<DeletePoll>()) {
    sl.registerLazySingleton<DeletePoll>(() => DeletePoll(sl()));
  }

  if (!sl.isRegistered<PollRepository>()) {
    sl.registerLazySingleton<PollRepository>(
      () => PollRepositoryImpl(remoteDataSource: sl()),
    );
  }

  if (!sl.isRegistered<PollRemoteDataSource>()) {
    sl.registerLazySingleton<PollRemoteDataSource>(
      () => PollRemoteDataSourceImpl(firestore: sl()),
    );
  }

  // ===========================================================================
  // Core
  // ===========================================================================
  if (!sl.isRegistered<DioClient>()) {
    sl.registerLazySingleton<DioClient>(() => DioClient(baseUrl: baseUrl));
  }

  // ===========================================================================
  // External
  // ===========================================================================
  if (!sl.isRegistered<FirebaseFirestore>()) {
    sl.registerLazySingleton<FirebaseFirestore>(
      () => firestore ?? FirebaseFirestore.instance,
    );
  }
}
