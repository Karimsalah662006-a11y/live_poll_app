import 'package:material_ui/material_ui.dart';

import '../../domain/entities/poll.dart';

/// Displays live vote percentages and animated progress bars for a [Poll].
class PollResultsSection extends StatelessWidget {
  const PollResultsSection({super.key, required this.poll, this.onMorePressed});

  final Poll poll;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasResults = poll.totalVotes > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              hasResults ? 'Results' : 'Responses',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: onMorePressed,
              icon: Icon(Icons.more_horiz, color: colorScheme.outline),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              tooltip: 'Result options',
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < poll.options.length; i++) ...[
          _OptionProgressRow(
            title: poll.options[i].title,
            percentage: poll.percentageFor(poll.options[i]),
            ratio: poll.ratioFor(poll.options[i]),
          ),
          if (i < poll.options.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _OptionProgressRow extends StatelessWidget {
  const _OptionProgressRow({
    required this.title,
    required this.percentage,
    required this.ratio,
  });

  final String title;
  final int percentage;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            Text(
              '$percentage%',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 3.5,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: ratio.clamp(0.0, 1.0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
