import '../../domain/entities/poll.dart';
import 'poll_option_model.dart';

class PollModel extends Poll {
  const PollModel({
    required super.id,
    required super.question,
    required super.options,
    super.isActive = true,
  });

  factory PollModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawOptions = map['options'] as List<dynamic>? ?? [];
    final parsedOptions = rawOptions.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      if (item is Map<String, dynamic>) {
        return PollOptionModel.fromMap(item, fallbackId: 'opt_$index');
      }
      return PollOptionModel.fromMap(const {}, fallbackId: 'opt_$index');
    }).toList();

    return PollModel(
      id: (docId ?? map['id'] ?? '').toString(),
      question: (map['question'] as String?) ?? '',
      options: parsedOptions,
      isActive: (map['isActive'] as bool?) ?? (map['is_active'] as bool?) ?? true,
    );
  }

  factory PollModel.fromJson(Map<String, dynamic> json) {
    return PollModel.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options
          .map(
            (opt) => opt is PollOptionModel
                ? opt.toMap()
                : PollOptionModel(
                    id: opt.id,
                    title: opt.title,
                    votes: opt.votes,
                  ).toMap(),
          )
          .toList(),
      'isActive': isActive,
    };
  }
}