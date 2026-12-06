import 'package:equatable/equatable.dart';

import '../../domain/entities/poll.dart';

enum PollStatus { initial, loading, loaded, error }

class PollState extends Equatable {
  final PollStatus status;
  final List<Poll> polls;
  final String? errorMessage;
  final String? submittingOptionId;

  const PollState({
    this.status = PollStatus.initial,
    this.polls = const [],
    this.errorMessage,
    this.submittingOptionId,
  });

  PollState copyWith({
    PollStatus? status,
    List<Poll>? polls,
    String? errorMessage,
    bool clearError = false,
    String? submittingOptionId,
    bool clearSubmittingOption = false,
  }) {
    return PollState(
      status: status ?? this.status,
      polls: polls ?? this.polls,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      submittingOptionId: clearSubmittingOption
          ? null
          : (submittingOptionId ?? this.submittingOptionId),
    );
  }

  @override
  List<Object?> get props => [status, polls, errorMessage, submittingOptionId];
}