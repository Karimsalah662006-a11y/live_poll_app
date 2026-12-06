import 'package:material_ui/material_ui.dart';

/// Rounded option row matching the Echomeet vote option card design.
class PollOptionTile extends StatelessWidget {
  const PollOptionTile({
    super.key,
    required this.title,
    this.isSelected = false,
    this.allowMultiple = false,
    this.onTap,
  });

  final String title;
  final bool isSelected;
  final bool allowMultiple;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final borderColor = isSelected
        ? colorScheme.primary
        : colorScheme.outlineVariant;

    return Material(
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.06)
          : colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _SelectionIndicator(
                isSelected: isSelected,
                allowMultiple: allowMultiple,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectionIndicator extends StatelessWidget {
  const _SelectionIndicator({
    required this.isSelected,
    required this.allowMultiple,
  });

  final bool isSelected;
  final bool allowMultiple;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: allowMultiple ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: allowMultiple ? BorderRadius.circular(6) : null,
        color: isSelected ? colorScheme.primary : Colors.transparent,
        border: Border.all(
          color: isSelected ? colorScheme.primary : colorScheme.outline,
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Icon(Icons.check, size: 14, color: colorScheme.onPrimary)
          : null,
    );
  }
}
