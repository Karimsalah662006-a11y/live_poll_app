import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_clean_starter/features/poll/data/models/poll_model.dart';
import 'package:flutter_clean_starter/features/poll/data/models/poll_option_model.dart';

void main() {
  group('PollModel & PollOptionModel', () {
    test('parses Firestore map with docId, options, and replies', () {
      final model = PollModel.fromMap({
        'question': "Let's roll?",
        'details': 'Sprint sync vote',
        'allowMultiple': true,
        'authorName': 'Rehan javed.',
        'createdAt': '2026-07-14T15:20:00.000',
        'options': [
          {'id': 'opt_0', 'title': 'Yes', 'votes': 3},
          {'text': 'No', 'votes_count': 1},
        ],
        'replies': [
          {
            'id': 'r1',
            'authorName': 'Owner',
            'message': 'Count me in!',
            'createdAt': '2026-07-14T15:22:00.000',
          },
        ],
      }, docId: 'doc_123');

      expect(model.id, 'doc_123');
      expect(model.question, "Let's roll?");
      expect(model.details, 'Sprint sync vote');
      expect(model.allowMultiple, isTrue);
      expect(model.totalVotes, 4);
      expect(
        model.options[1],
        const PollOptionModel(id: 'opt_1', title: 'No', votes: 1),
      );
      expect(model.percentageFor(model.options[0]), 75);
      expect(model.percentageFor(model.options[1]), 25);
      expect(model.replies.single.message, 'Count me in!');
    });

    test('serializes toMap and handles zero totalVotes safely', () {
      final model = PollModel(
        id: 'p1',
        question: 'Standup time?',
        createdAt: DateTime(2026, 7, 14, 15, 20),
        options: const [
          PollOptionModel(id: 'opt_0', title: 'Yes', votes: 0),
          PollOptionModel(id: 'opt_1', title: 'No', votes: 0),
        ],
      );

      expect(model.percentageFor(model.options.first), 0);
      expect(model.ratioFor(model.options.first), 0);

      final map = model.toMap();
      expect(map['id'], 'p1');
      expect(map['question'], 'Standup time?');
      expect((map['options'] as List).length, 2);
    });
  });
}
