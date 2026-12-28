import 'package:material_ui/material_ui.dart';

import 'package:calis/core/config/app_theme.dart';

/// A labelled value with minus and plus controls.
class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.label,
    required this.valueText,
    required this.onDecrease,
    required this.onIncrease,
    this.hint,
    this.compact = false,
  });

  final String label;
  final String valueText;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String? hint;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.stroke.withValues(alpha: 0.65)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: textTheme.bodySmall),
                const SizedBox(height: 3),
                Text(
                  valueText,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: compact ? 22 : 25,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'BarlowCondensed',
                    color: AppColors.text,
                  ),
                ),
                if (hint != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    hint!,
                    style: textTheme.bodySmall?.copyWith(fontSize: 11.5),
                  ),
                ],
              ],
            ),
          ),
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: 'Decrease $label',
            onPressed: onDecrease,
          ),
          SizedBox(width: compact ? 8 : 10),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: 'Increase $label',
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? AppColors.surfaceHigher : AppColors.surfaceHigh,
        shape: CircleBorder(
          side: BorderSide(
            color: enabled
                ? AppColors.stroke
                : AppColors.stroke.withValues(alpha: 0.35),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: 22,
              color: enabled
                  ? AppColors.text
                  : AppColors.muted.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}
