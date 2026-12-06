import 'package:equatable/equatable.dart';

/// Represents a reply/comment posted on a [Poll] card.
class PollReply extends Equatable {
  const PollReply({
    required this.id,
    required this.authorName,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final String message;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, authorName, message, createdAt];
}
