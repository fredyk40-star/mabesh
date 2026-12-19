import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/gmpc_theme.dart';

/// One header treatment shared by every tab: royal-blue gradient, rounded
/// bottom corners, optional logo, actions and an extra body area.
class GmpcPageHeader extends StatelessWidget {
  const GmpcPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showLogo = false,
    this.child,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showLogo;
  final Widget? child;

  static const Color _onGradient = Color(0xFFE8F0FE);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GmpcColors.primaryDark,
            GmpcColors.primary,
            GmpcColors.accent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(GmpcSizes.radiusHeader),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showLogo) ...[
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(GmpcSizes.radiusSmall),
                  ),
                  child: Image.asset(AppConstants.logoAsset),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GmpcText.title),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          color: _onGradient,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ...actions,
            ],
          ),
          if (child != null) ...[const SizedBox(height: 14), child!],
        ],
      ),
    );
  }
}
