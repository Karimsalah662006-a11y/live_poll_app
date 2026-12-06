import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/poll_reply.dart';

/// Data model for [PollReply] with Firestore-compatible serialization.
class PollReplyModel extends PollReply {
  const PollReplyModel({
    required super.id,
    required super.authorName,
    required super.message,
    required super.createdAt,
  });

  factory PollReplyModel.fromEntity(PollReply entity) {
    return PollReplyModel(
      id: entity.id,
      authorName: entity.authorName,
      message: entity.message,
      createdAt: entity.createdAt,
    );
  }

  factory PollReplyModel.fromMap(
    Map<String, dynamic> map, {
    String? fallbackId,
  }) {
    return PollReplyModel(
      id: (map['id'] ?? fallbackId ?? '').toString(),
      authorName: (map['authorName'] as String?) ?? 'Squad Member',
      message: (map['message'] as String?) ?? '',
      createdAt: parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'authorName': authorName,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Parses Firestore [Timestamp], ISO-8601 [String], or epoch [int] safely.
  static DateTime parseDateTime(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
