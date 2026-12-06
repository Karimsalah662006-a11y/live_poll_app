import 'package:equatable/equatable.dart';

/// Represents a single selectable option within a [Poll].
class PollOption extends Equatable {
  const PollOption({required this.id, required this.title, this.votes = 0});

  final String id;
  final String title;
  final int votes;

  PollOption copyWith({String? id, String? title, int? votes}) {
    return PollOption(
      id: id ?? this.id,
      title: title ?? this.title,
      votes: votes ?? this.votes,
    );
  }

  @override
  List<Object?> get props => [id, title, votes];
}
