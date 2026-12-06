import '../../domain/entities/poll_option.dart';

/// Data model for [PollOption] with map/JSON serialization.
class PollOptionModel extends PollOption {
  const PollOptionModel({
    required super.id,
    required super.title,
    super.votes = 0,
  });

  factory PollOptionModel.fromEntity(PollOption entity) {
    return PollOptionModel(
      id: entity.id,
      title: entity.title,
      votes: entity.votes,
    );
  }

  factory PollOptionModel.fromMap(
    Map<String, dynamic> map, {
    String? fallbackId,
  }) {
    return PollOptionModel(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      title: (map['title'] as String?) ?? (map['text'] as String?) ?? '',
      votes: ((map['votes'] as num?) ?? (map['votes_count'] as num?) ?? 0)
          .toInt(),
    );
  }

  factory PollOptionModel.fromJson(Map<String, dynamic> json) {
    return PollOptionModel.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'title': title, 'votes': votes};
  }
}
