import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/responsive.dart';
import '../bloc/poll_bloc.dart';
import '../bloc/poll_event.dart';
import '../bloc/poll_state.dart';
import '../widgets/poll_feed_card.dart';
import '../widgets/squad_feed_states.dart';
import 'create_vote_page.dart';

/// Main Echomeet Squad screen displaying search, filters, live polls, and nav.
class EchomeetSquadPage extends StatefulWidget {
  const EchomeetSquadPage({super.key});

  @override
  State<EchomeetSquadPage> createState() => _EchomeetSquadPageState();
}

class _EchomeetSquadPageState extends State<EchomeetSquadPage> {
  final TextEditingController _searchController = TextEditingController();
  int _currentTabIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateVote() async {
    final pollBloc = context.read<PollBloc>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: pollBloc, child: const CreateVotePage()),
      ),
    );
  }

  void _showTransientMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<PollBloc, PollState>(
      listenWhen: (previous, current) =>
          previous.actionErrorMessage != current.actionErrorMessage &&
          current.actionErrorMessage != null,
      listener: (context, state) {
        final message = state.actionErrorMessage;
        if (message != null) {
          _showTransientMessage(message);
          context.read<PollBloc>().add(const PollActionFeedbackCleared());
        }
      },
      child: ResponsiveLayout(
        mobile: (_) => _buildMobileScaffold(context, colorScheme),
        tablet: (_) =>
            _buildWideScaffold(context, colorScheme, isDesktop: false),
        desktop: (_) =>
            _buildWideScaffold(context, colorScheme, isDesktop: true),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, ColorScheme colorScheme) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.chevron_left, size: 28),
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        tooltip: 'Back',
      ),
      title: const Text('Echomeet squad'),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none_outlined),
          onPressed: () => _showTransientMessage('No new notifications'),
          tooltip: 'Notifications',
        ),
        IconButton(
          icon: const Icon(Icons.person_add_alt_1_outlined),
          onPressed: () => _showTransientMessage('Invite squad members'),
          tooltip: 'Invite members',
        ),
      ],
    );
  }

  Widget _buildMobileScaffold(BuildContext context, ColorScheme colorScheme) {
    return Scaffold(
      appBar: _buildAppBar(context, colorScheme),
      body: _buildTabContent(context),
      floatingActionButton: _currentTabIndex == 0
          ? FloatingActionButton(
              onPressed: _openCreateVote,
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              shape: const CircleBorder(),
              child: const Icon(Icons.edit_square),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTabIndex,
        onTap: (index) => setState(() => _currentTabIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: colorScheme.surface,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildWideScaffold(
    BuildContext context,
    ColorScheme colorScheme, {
    required bool isDesktop,
  }) {
    return Scaffold(
      appBar: _buildAppBar(context, colorScheme),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _currentTabIndex,
            onDestinationSelected: (index) =>
                setState(() => _currentTabIndex = index),
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingActionButton(
                onPressed: _openCreateVote,
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: const CircleBorder(),
                child: const Icon(Icons.edit_square),
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: Text('Home'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.calendar_today_outlined),
                label: Text('Calendar'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.chat_bubble_outline),
                label: Text('Chat'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline),
                label: Text('Profile'),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 1040 : 720),
                child: isDesktop && _currentTabIndex == 0
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildHomeFeed(context)),
                          const SizedBox(width: 24),
                          SizedBox(
                            width: 300,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: 16,
                                right: 16,
                              ),
                              child: _DesktopSummaryPanel(
                                onCreateVote: _openCreateVote,
                              ),
                            ),
                          ),
                        ],
                      )
                    : _buildTabContent(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(BuildContext context) {
    return switch (_currentTabIndex) {
      0 => _buildHomeFeed(context),
      1 => const _SectionPlaceholder(
        icon: Icons.calendar_today_outlined,
        title: 'Squad Calendar',
        subtitle: 'Upcoming standups and scheduled vote deadlines.',
      ),
      2 => const _SectionPlaceholder(
        icon: Icons.chat_bubble_outline,
        title: 'Squad Chat',
        subtitle: 'Team threads and follow-up discussions.',
      ),
      _ => const _SectionPlaceholder(
        icon: Icons.person_outline,
        title: 'Profile',
        subtitle: 'Manage your Echomeet squad preferences.',
      ),
    };
  }

  Widget _buildHomeFeed(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocBuilder<PollBloc, PollState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                children: [
                  _SquadSearchBar(
                    controller: _searchController,
                    onChanged: (value) {
                      context.read<PollBloc>().add(PollSearchChanged(value));
                    },
                    onMicPressed: () =>
                        _showTransientMessage('Voice search is coming soon'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CategoryChip(
                          icon: Icons.calendar_today_outlined,
                          label: 'Functions',
                          selected:
                              state.activeCategory ==
                              SquadFilterCategory.functions,
                          onTap: () => context.read<PollBloc>().add(
                            const PollCategoryChanged(
                              SquadFilterCategory.functions,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryChip(
                          icon: Icons.image_outlined,
                          label: 'Images',
                          selected:
                              state.activeCategory ==
                              SquadFilterCategory.images,
                          onTap: () => context.read<PollBloc>().add(
                            const PollCategoryChanged(
                              SquadFilterCategory.images,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CategoryChip(
                          icon: Icons.link,
                          label: 'URLs',
                          selected:
                              state.activeCategory == SquadFilterCategory.urls,
                          onTap: () => context.read<PollBloc>().add(
                            const PollCategoryChanged(SquadFilterCategory.urls),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (state.status) {
                PollStatus.initial ||
                PollStatus.loading => const PollFeedShimmer(),
                PollStatus.error => PollFeedErrorView(
                  message: state.errorMessage ?? 'Something went wrong.',
                  onRetry: () =>
                      context.read<PollBloc>().add(const PollWatchStarted()),
                ),
                PollStatus.loaded => _buildLoadedFeed(
                  context,
                  state,
                  colorScheme,
                ),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadedFeed(
    BuildContext context,
    PollState state,
    ColorScheme colorScheme,
  ) {
    final polls = state.filteredPolls;
    if (polls.isEmpty) {
      return PollFeedEmptyView(
        isFiltered: state.searchQuery.trim().isNotEmpty,
        onCreatePoll: _openCreateVote,
        onClearFilter: () {
          _searchController.clear();
          context.read<PollBloc>().add(const PollSearchChanged(''));
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<PollBloc>().add(const PollWatchStarted());
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: polls.length + 1,
        separatorBuilder: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Divider(height: 1, color: colorScheme.outlineVariant),
        ),
        itemBuilder: (context, index) {
          if (index == polls.length) {
            return const SquadAnnouncementCard();
          }

          final poll = polls[index];
          return PollFeedCard(
            poll: poll,
            selectedOptionIds: state.selectedOptionsFor(poll.id),
            hasVoted: state.hasVotedOn(poll.id),
            isSubmitting: state.submittingPollId == poll.id,
            onOptionToggled: (optionId) {
              context.read<PollBloc>().add(
                PollOptionToggled(
                  pollId: poll.id,
                  optionId: optionId,
                  allowMultiple: poll.allowMultiple,
                ),
              );
            },
            onSubmitVote: () {
              context.read<PollBloc>().add(PollVoteSubmitted(pollId: poll.id));
            },
            onReplySubmitted: (message) {
              context.read<PollBloc>().add(
                PollReplyAdded(pollId: poll.id, message: message),
              );
            },
            onDeletePoll: () {
              context.read<PollBloc>().add(PollDeleted(pollId: poll.id));
            },
          );
        },
      ),
    );
  }
}

class _SquadSearchBar extends StatelessWidget {
  const _SquadSearchBar({
    required this.controller,
    required this.onChanged,
    required this.onMicPressed,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onMicPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: colorScheme.onSurfaceVariant, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(
                hintText: 'Search',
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
            onPressed: onMicPressed,
            icon: Icon(
              Icons.mic_none,
              color: colorScheme.onSurfaceVariant,
              size: 20,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            tooltip: 'Voice search',
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colorScheme.primary.withValues(alpha: 0.1)
          : colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? colorScheme.primary : colorScheme.onSurface,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopSummaryPanel extends StatelessWidget {
  const _DesktopSummaryPanel({required this.onCreateVote});

  final VoidCallback onCreateVote;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<PollBloc, PollState>(
      builder: (context, state) {
        final totalPolls = state.polls.length;
        final totalVotes = state.polls.fold<int>(
          0,
          (sum, poll) => sum + poll.totalVotes,
        );

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Squad Overview',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$totalPolls active polls · $totalVotes total responses',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onCreateVote,
                    icon: const Icon(Icons.add),
                    label: const Text('New Vote'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionPlaceholder extends StatelessWidget {
  const _SectionPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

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
            Icon(icon, size: 48, color: colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
