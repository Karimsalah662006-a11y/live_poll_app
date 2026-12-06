import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/poll_model.dart';

abstract class PollRemoteDataSource {
  Stream<List<PollModel>> watchPolls();
  Future<PollModel> submitVote({
    required String pollId,
    required String optionId,
  });
}

class PollRemoteDataSourceImpl implements PollRemoteDataSource {
  final FirebaseFirestore firestore;
  final DioClient? apiClient;
  final String? apiKey;
  final String collectionName;

  const PollRemoteDataSourceImpl({
    required this.firestore,
    this.apiClient,
    this.apiKey,
    this.collectionName = 'polls',
  });

  @override
  Stream<List<PollModel>> watchPolls() {
    try {
      return firestore.collection(collectionName).snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => PollModel.fromMap(doc.data(), docId: doc.id))
            .toList();
      });
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Firestore stream error');
    }
  }

  @override
  Future<PollModel> submitVote({
    required String pollId,
    required String optionId,
  }) async {
    try {
      final docRef = firestore.collection(collectionName).doc(pollId);

      await firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        final data = snapshot.data();
        if (!snapshot.exists || data == null) {
          throw ServerException(message: 'Poll not found');
        }

        final rawOptions = List<dynamic>.from(
          data['options'] as List<dynamic>? ?? [],
        );
        var optionFound = false;

        final updatedOptions = rawOptions.asMap().entries.map((entry) {
          final index = entry.key;
          final currentOption = Map<String, dynamic>.from(
            entry.value as Map<String, dynamic>,
          );
          final currentId = (currentOption['id'] ?? 'opt_$index').toString();

          if (currentId == optionId) {
            optionFound = true;
            final currentVotes = ((currentOption['votes'] as num?) ?? 0).toInt();
            currentOption['votes'] = currentVotes + 1;
          }
          return currentOption;
        }).toList();

        if (!optionFound) {
          throw ServerException(message: 'Option not found');
        }

        transaction.update(docRef, {'options': updatedOptions});
      });

      final updatedSnapshot = await docRef.get();
      final updatedData = updatedSnapshot.data();
      if (!updatedSnapshot.exists || updatedData == null) {
        throw ServerException(message: 'Updated poll not found');
      }

      return PollModel.fromMap(updatedData, docId: updatedSnapshot.id);
    } on FirebaseException catch (e) {
      throw ServerException(message: e.message ?? 'Firestore transaction error');
    }
  }
}