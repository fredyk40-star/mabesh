import 'package:flutter/material.dart';

import '../../data/services/live_date_service.dart';

/// Compact year switcher for gradient headers. Moving past the live year
/// is blocked because a future welfare year has not started yet.
class YearSwitcher extends StatelessWidget {
  const YearSwitcher({
    super.key,
    required this.year,
    required this.onChanged,
    this.enabled = true,
  });

  final int year;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final currentYear = const LiveDateService().currentYear();
    final canGoBack = enabled;
    final canGoNext = enabled && year < currentYear;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: canGoBack ? () => onChanged(year - 1) : null,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: EdgeInsets.zero,
            tooltip: 'Previous year',
            icon: Icon(
              Icons.chevron_left,
              color: canGoBack ? Colors.white : Colors.white38,
            ),
          ),
          Text(
            '$year',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            onPressed: canGoNext ? () => onChanged(year + 1) : null,
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            padding: EdgeInsets.zero,
            tooltip: 'Next year',
            icon: Icon(
              Icons.chevron_right,
              color: canGoNext ? Colors.white : Colors.white38,
            ),
          ),
        ],
      ),
    );
  }
}
