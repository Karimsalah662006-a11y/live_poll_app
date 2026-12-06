import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/responsive.dart';
import '../bloc/poll_bloc.dart';
import 'card_overview_page.dart';

enum _RecommendedPreset { selectAll, no, yes }

/// Poll creation screen ("Votes / Set up a new vote").
class CreateVotePage extends StatefulWidget {
  const CreateVotePage({super.key});

  @override
  State<CreateVotePage> createState() => _CreateVotePageState();
}

class _CreateVotePageState extends State<CreateVotePage> {
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  _RecommendedPreset _activePreset = _RecommendedPreset.selectAll;
  bool _selectMultiple = false;

  @override
  void initState() {
    super.initState();
    _questionController.addListener(_onFormChanged);
    for (final controller in _optionControllers) {
      controller.addListener(_onFormChanged);
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _detailsController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {});
  }

  List<String> get _validOptions => _optionControllers
      .map((c) => c.text.trim())
      .where((text) => text.isNotEmpty)
      .toList();

  bool get _canPreview =>
      _questionController.text.trim().isNotEmpty && _validOptions.length >= 2;

  void _applyPreset(_RecommendedPreset preset) {
    setState(() {
      _activePreset = preset;
      switch (preset) {
        case _RecommendedPreset.selectAll:
          _ensureMinimumOptions(2);
          _optionControllers[0].text = 'Yes';
          _optionControllers[1].text = 'No';
        case _RecommendedPreset.no:
          _ensureMinimumOptions(2);
          _optionControllers[0].text = 'No';
          if (_optionControllers[1].text.trim().isEmpty) {
            _optionControllers[1].text = 'Yes';
          }
        case _RecommendedPreset.yes:
          _ensureMinimumOptions(2);
          _optionControllers[0].text = 'Yes';
          if (_optionControllers[1].text.trim().isEmpty) {
            _optionControllers[1].text = 'No';
          }
      }
    });
  }

  void _ensureMinimumOptions(int count) {
    while (_optionControllers.length < count) {
      final controller = TextEditingController()..addListener(_onFormChanged);
      _optionControllers.add(controller);
    }
  }

  void _addOptionField() {
    setState(() {
      final controller = TextEditingController()..addListener(_onFormChanged);
      _optionControllers.add(controller);
    });
  }

  void _removeOptionField(int index) {
    if (_optionControllers.length <= 2) return;
    setState(() {
      final removed = _optionControllers.removeAt(index);
      removed.dispose();
    });
  }

  void _resetDraft() {
    setState(() {
      _questionController.clear();
      _detailsController.clear();
      for (var i = 0; i < _optionControllers.length; i++) {
        if (i >= 2) {
          _optionControllers[i].dispose();
        } else {
          _optionControllers[i].clear();
        }
      }
      if (_optionControllers.length > 2) {
        _optionControllers.removeRange(2, _optionControllers.length);
      }
      _activePreset = _RecommendedPreset.selectAll;
      _selectMultiple = false;
    });
  }

  Future<void> _openOverview() async {
    if (!_canPreview) return;
    final pollBloc = context.read<PollBloc>();
    final draft = PollDraft(
      question: _questionController.text.trim(),
      details: _detailsController.text.trim().isEmpty
          ? null
          : _detailsController.text.trim(),
      optionTitles: _validOptions,
      allowMultiple: _selectMultiple,
    );

    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider.value(
          value: pollBloc,
          child: CardOverviewPage(draft: draft),
        ),
      ),
    );

    if (sent == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Close',
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Votes',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Set up a new vote',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _resetDraft,
            tooltip: 'Clear draft',
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveLayout(
          mobile: (_) => _buildBody(
            context,
            colorScheme,
            textTheme,
            maxWidth: double.infinity,
          ),
          tablet: (_) =>
              _buildBody(context, colorScheme, textTheme, maxWidth: 620),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme, {
    required double maxWidth,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _questionController,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'Question',
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: colorScheme.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _detailsController,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Enter details (optional)',
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Recommended option',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _PresetButton(
                            label: 'Select all',
                            selected:
                                _activePreset == _RecommendedPreset.selectAll,
                            onTap: () =>
                                _applyPreset(_RecommendedPreset.selectAll),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PresetButton(
                            label: 'No',
                            selected: _activePreset == _RecommendedPreset.no,
                            onTap: () => _applyPreset(_RecommendedPreset.no),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _PresetButton(
                            label: 'Yes',
                            selected: _activePreset == _RecommendedPreset.yes,
                            onTap: () => _applyPreset(_RecommendedPreset.yes),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'Choose option',
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _addOptionField,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add option'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < _optionControllers.length; i++) ...[
                      _OptionInputRow(
                        controller: _optionControllers[i],
                        hintText: 'Option ${i + 1}',
                        canRemove: _optionControllers.length > 2,
                        onRemove: () => _removeOptionField(i),
                      ),
                      if (i < _optionControllers.length - 1)
                        const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Text(
                          'Select multiple',
                          style: textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Switch.adaptive(
                          value: _selectMultiple,
                          onChanged: (value) {
                            setState(() => _selectMultiple = value);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _canPreview ? _openOverview : null,
                  child: const Text('Overview'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colorScheme.primary : colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionInputRow extends StatelessWidget {
  const _OptionInputRow({
    required this.controller,
    required this.hintText,
    required this.canRemove,
    required this.onRemove,
  });

  final TextEditingController controller;
  final String hintText;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hintText,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (canRemove)
            IconButton(
              onPressed: onRemove,
              icon: Icon(Icons.close, size: 18, color: colorScheme.outline),
              tooltip: 'Remove option',
            )
          else
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.outline, width: 1.5),
              ),
            ),
        ],
      ),
    );
  }
}
