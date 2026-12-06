import '../entities/poll_option.dart';

class Poll{
  final String id;
  final String question;
  final List<PollOption> options;
  final bool isActive;
  
  const Poll({
    required this.id,
    required this.question,
    required this.options,
     this.isActive = true
  });
  int get totalVotes => options.fold(0, (sum, item) => sum + item.votes);
}