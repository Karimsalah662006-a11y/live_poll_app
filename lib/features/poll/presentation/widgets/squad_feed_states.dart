import 'package:material_ui/material_ui.dart';

/// Shimmer / skeleton placeholder shown while polls are loading.
class PollFeedShimmer extends StatefulWidget {
  const PollFeedShimmer({super.key});

  @override
  State<PollFeedShimmer> createState() => _PollFeedShimmerState();
}

class _PollFeedShimmerState extends State<PollFeedShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final base = colorScheme.surfaceContainerHighest;
    final highlight = colorScheme.surfaceContainerLow;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final fill = Color.lerp(base, highlight, _controller.value) ?? base;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: 2,
          separatorBuilder: (_, _) => const SizedBox(height: 20),
          itemBuilder: (_, _) => _SkeletonCard(fill: fill),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.fill});

  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _box(width: 40, height: 40, radius: 20),
            const SizedBox(width: 12),
            _box(width: 140, height: 16, radius: 8),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _box(width: 90, height: 14, radius: 6),
            _box(width: 110, height: 14, radius: 6),
          ],
        ),
        const SizedBox(height: 12),
        _box(width: double.infinity, height: 52, radius: 14),
        const SizedBox(height: 10),
        _box(width: double.infinity, height: 52, radius: 14),
        const SizedBox(height: 18),
        _box(width: 90, height: 16, radius: 6),
        const SizedBox(height: 10),
        _box(width: double.infinity, height: 6, radius: 4),
        const SizedBox(height: 14),
        _box(width: double.infinity, height: 6, radius: 4),
      ],
    );
  }

  Widget _box({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Error state with a clear message and retry action.
class PollFeedErrorView extends StatelessWidget {
  const PollFeedErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: colorScheme.error),
            const SizedBox(height: 14),
            Text(
              'Unable to load live polls',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Intentional empty state when no polls exist or match the search query.
class PollFeedEmptyView extends StatelessWidget {
  const PollFeedEmptyView({
    super.key,
    required this.isFiltered,
    required this.onCreatePoll,
    this.onClearFilter,
  });

  final bool isFiltered;
  final VoidCallback onCreatePoll;
  final VoidCallback? onClearFilter;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withValues(alpha: 0.1),
              ),
              child: Icon(
                isFiltered ? Icons.search_off : Icons.how_to_vote_outlined,
                size: 32,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered ? 'No matching votes found' : 'No votes yet',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Try adjusting your search keywords.'
                  : 'Start a live squad vote to collect instant team feedback.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (isFiltered && onClearFilter != null)
              OutlinedButton(
                onPressed: onClearFilter,
                child: const Text('Clear search'),
              )
            else
              FilledButton.icon(
                onPressed: onCreatePoll,
                icon: const Icon(Icons.add),
                label: const Text('Set up a new vote'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Static squad feed post matching the lower "Weekly meeting" card in the UI.
class SquadAnnouncementCard extends StatelessWidget {
  const SquadAnnouncementCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: colorScheme.primary.withValues(alpha: 0.15),
              child: Icon(Icons.person, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Owner',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                Text(
                  '11:10 AM',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Icon(Icons.edit_outlined, size: 18, color: colorScheme.outline),
            const SizedBox(width: 12),
            Icon(Icons.more_horiz, color: colorScheme.outline),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Weekly meeting',
          style: textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          "Hi everyone, I'll get us started on our first weekly standup. Here's the agenda! Bear...",
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
