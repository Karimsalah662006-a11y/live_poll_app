import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll.dart';
import '../repositories/poll_repository.dart';

/// Streams the live list of polls from [PollRepository].
class WatchPolls implements StreamUseCase<List<Poll>, NoParams> {
  const WatchPolls(this.repository);

  final PollRepository repository;

  @override
  Stream<Either<Failure, List<Poll>>> call(NoParams params) {
    return repository.watchPolls();
  }
}
