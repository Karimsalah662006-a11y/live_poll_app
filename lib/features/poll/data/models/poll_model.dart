import '../../domain/entities/poll.dart';
import 'poll_option_model.dart';
import 'poll_reply_model.dart';

/// Data model for [Poll] handling Firestore/JSON conversion.
class PollModel extends Poll {
  const PollModel({
    required super.id,
    required super.question,
    required super.options,
    required super.createdAt,
    super.details,
    super.allowMultiple = false,
    super.authorName = 'Rehan javed.',
    super.isActive = true,
    super.replies = const [],
  });

  factory PollModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    final rawOptions = map['options'] as List<dynamic>? ?? const [];
    final parsedOptions = rawOptions.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      if (item is Map<String, dynamic>) {
        return PollOptionModel.fromMap(item, fallbackId: 'opt_$index');
      }
      if (item is Map) {
        return PollOptionModel.fromMap(
          Map<String, dynamic>.from(item),
          fallbackId: 'opt_$index',
        );
      }
      return PollOptionModel.fromMap(const {}, fallbackId: 'opt_$index');
    }).toList();

    final rawReplies = map['replies'] as List<dynamic>? ?? const [];
    final parsedReplies = rawReplies.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      if (item is Map<String, dynamic>) {
        return PollReplyModel.fromMap(item, fallbackId: 'reply_$index');
      }
      if (item is Map) {
        return PollReplyModel.fromMap(
          Map<String, dynamic>.from(item),
          fallbackId: 'reply_$index',
        );
      }
      return PollReplyModel.fromMap(const {}, fallbackId: 'reply_$index');
    }).toList();

    final rawDetails = map['details'] as String?;

    return PollModel(
      id: (docId ?? map['id'] ?? '').toString(),
      question: (map['question'] as String?) ?? '',
      details: (rawDetails != null && rawDetails.trim().isNotEmpty)
          ? rawDetails
          : null,
      options: parsedOptions,
      allowMultiple:
          (map['allowMultiple'] as bool?) ??
          (map['allow_multiple'] as bool?) ??
          false,
      authorName:
          (map['authorName'] as String?) ??
          (map['author_name'] as String?) ??
          'Rehan javed.',
      createdAt: PollReplyModel.parseDateTime(
        map['createdAt'] ?? map['created_at'],
      ),
      isActive:
          (map['isActive'] as bool?) ?? (map['is_active'] as bool?) ?? true,
      replies: parsedReplies,
    );
  }

  factory PollModel.fromJson(Map<String, dynamic> json) {
    return PollModel.fromMap(json);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      if (details != null && details!.trim().isNotEmpty) 'details': details,
      'options': options
          .map((opt) => PollOptionModel.fromEntity(opt).toMap())
          .toList(),
      'allowMultiple': allowMultiple,
      'authorName': authorName,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'replies': replies
          .map((reply) => PollReplyModel.fromEntity(reply).toMap())
          .toList(),
    };
  }
}
