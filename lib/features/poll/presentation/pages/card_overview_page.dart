import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/responsive.dart';
import '../bloc/poll_bloc.dart';
import '../bloc/poll_event.dart';
import '../bloc/poll_state.dart';
import '../widgets/poll_option_tile.dart';

/// Draft data passed from [CreateVotePage] to [CardOverviewPage].
class PollDraft {
  const PollDraft({
    required this.question,
    required this.optionTitles,
    this.details,
    this.allowMultiple = false,
  });

  final String question;
  final String? details;
  final List<String> optionTitles;
  final bool allowMultiple;
}

/// Preview screen ("Card overview") before sending a new vote to the squad.
class CardOverviewPage extends StatefulWidget {
  const CardOverviewPage({super.key, required this.draft});

  final PollDraft draft;

  @override
  State<CardOverviewPage> createState() => _CardOverviewPageState();
}

class _CardOverviewPageState extends State<CardOverviewPage> {
  final Set<int> _previewSelectedIndices = {};
  late int _initialCreatedCount;

  @override
  void initState() {
    super.initState();
    _initialCreatedCount = context.read<PollBloc>().state.pollCreatedCount;
  }

  void _togglePreviewOption(int index) {
    setState(() {
      if (widget.draft.allowMultiple) {
        if (!_previewSelectedIndices.remove(index)) {
          _previewSelectedIndices.add(index);
        }
      } else {
        _previewSelectedIndices
          ..clear()
          ..add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<PollBloc, PollState>(
      listenWhen: (previous, current) =>
          previous.pollCreatedCount != current.pollCreatedCount ||
          previous.actionErrorMessage != current.actionErrorMessage,
      listener: (context, state) {
        if (state.pollCreatedCount > _initialCreatedCount) {
          Navigator.of(context).pop(true);
          return;
        }
        if (state.actionErrorMessage != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.actionErrorMessage!)));
          context.read<PollBloc>().add(const PollActionFeedbackCleared());
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: state.isCreatingPoll
                  ? null
                  : () => Navigator.of(context).pop(false),
              tooltip: 'Close overview',
            ),
            title: const Text('Card overview'),
          ),
          body: SafeArea(
            child: ResponsiveLayout(
              mobile: (_) => _buildContent(
                context,
                colorScheme,
                textTheme,
                state.isCreatingPoll,
                maxWidth: double.infinity,
              ),
              tablet: (_) => _buildContent(
                context,
                colorScheme,
                textTheme,
                state.isCreatingPoll,
                maxWidth: 620,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    bool isSending, {
    required double maxWidth,
  }) {
    final draft = widget.draft;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Here's an overview of the card you'll be sending.",
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                draft.question,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              if (draft.details != null &&
                  draft.details!.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  draft.details!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Text(
                draft.allowMultiple
                    ? 'Submit vote · Multiple choices allowed'
                    : 'Submit vote',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < draft.optionTitles.length; i++) ...[
                PollOptionTile(
                  title: draft.optionTitles[i],
                  allowMultiple: draft.allowMultiple,
                  isSelected: _previewSelectedIndices.contains(i),
                  onTap: () => _togglePreviewOption(i),
                ),
                if (i < draft.optionTitles.length - 1)
                  const SizedBox(height: 12),
              ],
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: isSending
                          ? null
                          : () => Navigator.of(context).pop(false),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.surfaceContainerHigh,
                        foregroundColor: colorScheme.onSurface,
                      ),
                      child: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FilledButton(
                      onPressed: isSending
                          ? null
                          : () {
                              context.read<PollBloc>().add(
                                PollCreated(
                                  question: draft.question,
                                  details: draft.details,
                                  optionTitles: draft.optionTitles,
                                  allowMultiple: draft.allowMultiple,
                                ),
                              );
                            },
                      child: isSending
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : const Text('Send'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
