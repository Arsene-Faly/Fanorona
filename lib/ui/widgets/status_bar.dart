// lib/ui/widgets/status_bar.dart

import 'package:flutter/material.dart';
import '../../game/game_state.dart';
import '../../theme/fanorona_theme.dart';

class StatusBar extends StatelessWidget {
  final GameState state;

  const StatusBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    final Color borderColor;
    final Color bgColor;

    if (state.isGameOver) {
      textColor = FanoronaColors.gold;
      borderColor = FanoronaColors.gold.withOpacity(0.5);
      bgColor = FanoronaColors.gold.withOpacity(0.08);
    } else if (state.isErrorMessage) {
      textColor = FanoronaColors.errorColor;
      borderColor = FanoronaColors.errorColor.withOpacity(0.4);
      bgColor = FanoronaColors.errorColor.withOpacity(0.06);
    } else if (state.isChainMessage) {
      textColor = FanoronaColors.chainPurple;
      borderColor = FanoronaColors.chainPurple.withOpacity(0.4);
      bgColor = FanoronaColors.chainPurple.withOpacity(0.06);
    } else if (state.isCaptureMessage) {
      textColor = FanoronaColors.warningColor;
      borderColor = FanoronaColors.warningColor.withOpacity(0.4);
      bgColor = FanoronaColors.warningColor.withOpacity(0.06);
    } else {
      textColor = FanoronaColors.textPrimary;
      borderColor = FanoronaColors.borderColor;
      bgColor = FanoronaColors.panelBg2;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STATUT',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              state.statusMessage,
              key: ValueKey(state.statusMessage),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: textColor,
                fontSize: 11,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}