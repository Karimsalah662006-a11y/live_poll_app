import 'package:material_ui/material_ui.dart';

import '../../domain/entities/poll.dart';
import 'poll_option_tile.dart';
import 'poll_results_section.dart';

/// Main interactive poll card rendered inside the Echomeet Squad feed.
class PollFeedCard extends StatefulWidget {
  const PollFeedCard({
    super.key,
    required this.poll,
    required this.selectedOptionIds,
    required this.hasVoted,
    required this.isSubmitting,
    required this.onOptionToggled,
    required this.onSubmitVote,
    required this.onReplySubmitted,
    required this.onDeletePoll,
  });

  final Poll poll;
  final Set<String> selectedOptionIds;
  final bool hasVoted;
  final bool isSubmitting;
  final ValueChanged<String> onOptionToggled;
  final VoidCallback onSubmitVote;
  final ValueChanged<String> onReplySubmitted;
  final VoidCallback onDeletePoll;

  @override
  State<PollFeedCard> createState() => _PollFeedCardState();
}

class _PollFeedCardState extends State<PollFeedCard> {
  final TextEditingController _replyController = TextEditingController();

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _handleReplySubmit() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;
    widget.onReplySubmitted(text);
    _replyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final poll = widget.poll;
    final hasSelection = widget.selectedOptionIds.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PollHeader(
          authorName: poll.authorName,
          onDeletePoll: widget.onDeletePoll,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            InkWell(
              onTap: widget.isSubmitting || !hasSelection
                  ? null
                  : widget.onSubmitVote,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.isSubmitting ? 'Submitting...' : 'Submit vote',
                      style: textTheme.bodyMedium?.copyWith(
                        color: hasSelection || !widget.hasVoted
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (widget.isSubmitting) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Spacer(),
            Text(
              _formatTimestamp(poll.createdAt),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (poll.question.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            poll.question,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ],
        if (poll.details != null && poll.details!.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            poll.details!,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        for (var i = 0; i < poll.options.length; i++) ...[
          PollOptionTile(
            title: poll.options[i].title,
            allowMultiple: poll.allowMultiple,
            isSelected: widget.selectedOptionIds.contains(poll.options[i].id),
            onTap: widget.isSubmitting
                ? null
                : () => widget.onOptionToggled(poll.options[i].id),
          ),
          if (i < poll.options.length - 1) const SizedBox(height: 10),
        ],
        if (widget.hasVoted) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Your feedback has been transmitted to the app.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        PollResultsSection(poll: poll),
        const SizedBox(height: 16),
        if (poll.replies.isNotEmpty) ...[
          for (final reply in poll.replies)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.subdirectory_arrow_right,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        children: [
                          TextSpan(
                            text: '${reply.authorName}: ',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: reply.message),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
        ],
        _ReplyInputBar(
          controller: _replyController,
          onSubmit: _handleReplySubmit,
        ),
        if (poll.totalVotes > 0) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(
              poll.totalVotes == 1
                  ? '1 result has come in'
                  : '${poll.totalVotes} results have come in',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }

  static String _formatTimestamp(DateTime dateTime) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final local = dateTime.toLocal();
    final month = months[local.month - 1];
    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    return '$month ${local.day} at $hour12:$minute $period';
  }
}

class _PollHeader extends StatelessWidget {
  const _PollHeader({required this.authorName, required this.onDeletePoll});

  final String authorName;
  final VoidCallback onDeletePoll;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colorScheme.primary,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colorScheme.onPrimary.withValues(alpha: 0.9),
                width: 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              'VOTE',
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontSize: 7.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                authorName,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              Text(
                'vote',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_horiz, color: colorScheme.outline),
          onSelected: (value) {
            if (value == 'delete') onDeletePoll();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'delete', child: Text('Delete vote')),
          ],
        ),
      ],
    );
  }
}

class _ReplyInputBar extends StatelessWidget {
  const _ReplyInputBar({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.reply, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: 'Reply...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          IconButton(
            onPressed: controller.clear,
            icon: Icon(
              Icons.delete_outline,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'Clear reply',
          ),
        ],
      ),
    );
  }
}
