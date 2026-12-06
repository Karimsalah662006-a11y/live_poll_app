import 'package:equatable/equatable.dart';

import 'poll_option.dart';
import 'poll_reply.dart';

/// Core domain entity representing a live poll in the squad feed.
class Poll extends Equatable {
  const Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.createdAt,
    this.details,
    this.allowMultiple = false,
    this.authorName = 'Rehan javed.',
    this.isActive = true,
    this.replies = const [],
  });

  final String id;
  final String question;
  final String? details;
  final List<PollOption> options;
  final bool allowMultiple;
  final String authorName;
  final DateTime createdAt;
  final bool isActive;
  final List<PollReply> replies;

  /// Total number of votes cast across all options.
  int get totalVotes => options.fold(0, (sum, item) => sum + item.votes);

  /// Vote ratio (0.0 to 1.0) for a given [option].
  double ratioFor(PollOption option) {
    if (totalVotes <= 0) return 0;
    return option.votes / totalVotes;
  }

  /// Rounded vote percentage (0 to 100) for a given [option].
  int percentageFor(PollOption option) {
    if (totalVotes <= 0) return 0;
    return ((option.votes / totalVotes) * 100).round();
  }

  Poll copyWith({
    String? id,
    String? question,
    String? details,
    List<PollOption>? options,
    bool? allowMultiple,
    String? authorName,
    DateTime? createdAt,
    bool? isActive,
    List<PollReply>? replies,
  }) {
    return Poll(
      id: id ?? this.id,
      question: question ?? this.question,
      details: details ?? this.details,
      options: options ?? this.options,
      allowMultiple: allowMultiple ?? this.allowMultiple,
      authorName: authorName ?? this.authorName,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      replies: replies ?? this.replies,
    );
  }

  @override
  List<Object?> get props => [
    id,
    question,
    details,
    options,
    allowMultiple,
    authorName,
    createdAt,
    isActive,
    replies,
  ];
}
