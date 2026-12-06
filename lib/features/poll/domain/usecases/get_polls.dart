import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/poll.dart';
import'../repositories/poll_repositories.dart';

class GetPolls {
  final PollRepositories repositories;
  const GetPolls(this.repositories);
  Stream<Either<Failure, List<Poll>>> call(){
    return repositories.getPolls();
  }
}
