import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../models/poll_model.dart';
import '../models/poll_option_model.dart';
import '../models/poll_reply_model.dart';

/// Remote data source contract for Firestore-backed polls.
abstract class PollRemoteDataSource {
  Stream<List<PollModel>> watchPolls();

  Future<PollModel> submitVote({
    required String pollId,
    required List<String> optionIds,
  });

  Future<PollModel> createPoll({
    required String question,
    String? details,
    required List<String> optionTitles,
    required bool allowMultiple,
    String authorName = 'Rehan javed.',
  });

  Future<PollModel> addReply({
    required String pollId,
    required String authorName,
    required String message,
  });

  Future<void> deletePoll({required String pollId});
}

/// Cloud Firestore implementation of [PollRemoteDataSource].
class PollRemoteDataSourceImpl implements PollRemoteDataSource {
  const PollRemoteDataSourceImpl({
    required this.firestore,
    this.collectionName = 'polls',
  });

  final FirebaseFirestore firestore;
  final String collectionName;

  @override
  Stream<List<PollModel>> watchPolls() {
    return firestore
        .collection(collectionName)
        .snapshots()
        .map((snapshot) {
          final polls = snapshot.docs
              .map((doc) => PollModel.fromMap(doc.data(), docId: doc.id))
              .toList();
          polls.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return polls;
        })
        .transform(
          StreamTransformer<List<PollModel>, List<PollModel>>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              if (error is FirebaseException) {
                sink.addError(
                  RealtimeException(
                    message: error.message ?? 'Firestore stream error',
                  ),
                  stackTrace,
                );
                return;
              }
              sink.addError(
                RealtimeException(message: error.toString()),
                stackTrace,
              );
            },
          ),
        );
  }

  @override
  Future<PollModel> submitVote({
    required String pollId,
    required List<String> optionIds,
  }) async {
    if (optionIds.isEmpty) {
      throw const ServerException(message: 'Select at least one option');
    }

    try {
      final docRef = firestore.collection(collectionName).doc(pollId);
      final targetIds = optionIds.toSet();

      return await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        final data = snapshot.data();
        if (!snapshot.exists || data == null) {
          throw const ServerException(message: 'Poll not found');
        }

        final poll = PollModel.fromMap(data, docId: snapshot.id);
        final matchedIds = <String>{};

        final updatedOptions = poll.options.map((option) {
          if (targetIds.contains(option.id)) {
            matchedIds.add(option.id);
            return PollOptionModel(
              id: option.id,
              title: option.title,
              votes: option.votes + 1,
            );
          }
          return PollOptionModel.fromEntity(option);
        }).toList();

        if (matchedIds.isEmpty) {
          throw const ServerException(message: 'Option not found');
        }

        final updatedPoll = PollModel(
          id: poll.id,
          question: poll.question,
          details: poll.details,
          options: updatedOptions,
          allowMultiple: poll.allowMultiple,
          authorName: poll.authorName,
          createdAt: poll.createdAt,
          isActive: poll.isActive,
          replies: poll.replies,
        );

        transaction.update(docRef, {
          'options': updatedOptions.map((opt) => opt.toMap()).toList(),
        });

        return updatedPoll;
      });
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerException(
        message: e.message ?? 'Firestore transaction error',
      );
    }
  }

  @override
  Future<PollModel> createPoll({
    required String question,
    String? details,
    required List<String> optionTitles,
    required bool allowMultiple,
    String authorName = 'Rehan javed.',
  }) async {
    try {
      final docRef = firestore.collection(collectionName).doc();
      final now = DateTime.now();
      final options = optionTitles.asMap().entries.map((entry) {
        return PollOptionModel(
          id: 'opt_${entry.key}',
          title: entry.value.trim(),
          votes: 0,
        );
      }).toList();

      final newPoll = PollModel(
        id: docRef.id,
        question: question.trim(),
        details: (details != null && details.trim().isNotEmpty)
            ? details.trim()
            : null,
        options: options,
        allowMultiple: allowMultiple,
        authorName: authorName,
        createdAt: now,
        isActive: true,
        replies: const [],
      );

      await docRef.set(newPoll.toMap());
      return newPoll;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to create poll');
    }
  }

  @override
  Future<PollModel> addReply({
    required String pollId,
    required String authorName,
    required String message,
  }) async {
    try {
      final docRef = firestore.collection(collectionName).doc(pollId);

      return await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        final data = snapshot.data();
        if (!snapshot.exists || data == null) {
          throw const ServerException(message: 'Poll not found');
        }

        final poll = PollModel.fromMap(data, docId: snapshot.id);
        final newReply = PollReplyModel(
          id: 'reply_${DateTime.now().microsecondsSinceEpoch}',
          authorName: authorName,
          message: message.trim(),
          createdAt: DateTime.now(),
        );

        final updatedReplies = [
          ...poll.replies.map(PollReplyModel.fromEntity),
          newReply,
        ];

        final updatedPoll = PollModel(
          id: poll.id,
          question: poll.question,
          details: poll.details,
          options: poll.options,
          allowMultiple: poll.allowMultiple,
          authorName: poll.authorName,
          createdAt: poll.createdAt,
          isActive: poll.isActive,
          replies: updatedReplies,
        );

        transaction.update(docRef, {
          'replies': updatedReplies.map((r) => r.toMap()).toList(),
        });

        return updatedPoll;
      });
    } on ServerException {
      rethrow;
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to add reply');
    }
  }

  @override
  Future<void> deletePoll({required String pollId}) async {
    try {
      await firestore.collection(collectionName).doc(pollId).delete();
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to delete poll');
    }
  }
}
