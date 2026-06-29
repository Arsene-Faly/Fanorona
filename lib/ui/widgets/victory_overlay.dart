// lib/ui/widgets/victory_overlay.dart

import 'package:flutter/material.dart';
import '../../models/game_constants.dart';
import '../../theme/fanorona_theme.dart';

class VictoryOverlay extends StatelessWidget {
  final Player winner;
  final int whitePieces;
  final int blackPieces;
  final int whiteCaptures;
  final int blackCaptures;
  final VoidCallback onNewGame;

  const VictoryOverlay({
    super.key,
    required this.winner,
    required this.whitePieces,
    required this.blackPieces,
    required this.whiteCaptures,
    required this.blackCaptures,
    required this.onNewGame,
  });

  @override
  Widget build(BuildContext context) {
    final isWhiteWin = winner == Player.white;

    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: FanoronaColors.panelBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FanoronaColors.gold, width: 1.5),
            boxShadow: [
              BoxShadow(color: FanoronaColors.gold.withOpacity(0.2), blurRadius: 24, spreadRadius: 2),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Crown icon area
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isWhiteWin ? const Color(0xFFF5F0E8) : const Color(0xFF2A1F14),
                  border: Border.all(color: FanoronaColors.gold, width: 2),
                  boxShadow: [BoxShadow(color: FanoronaColors.gold.withOpacity(0.3), blurRadius: 12)],
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'VICTOIRE',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: FanoronaColors.gold,
                  fontSize: 14,
                  letterSpacing: 6,
                ),
              ),
              const SizedBox(height: 6),

              Text(
                isWhiteWin ? 'Les Blancs Gagnent' : 'Les Noirs Gagnent',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 22,
                  color: FanoronaColors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // Stats
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: FanoronaColors.panelBg2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: FanoronaColors.borderColor),
                ),
                child: Column(
                  children: [
                    _statRow(context, 'Pions Blancs restants', '$whitePieces', isWhiteWin),
                    const SizedBox(height: 6),
                    _statRow(context, 'Pions Noirs restants', '$blackPieces', !isWhiteWin),
                    const Divider(color: FanoronaColors.borderColor, height: 16),
                    _statRow(context, 'Captures Blancs', '+$whiteCaptures', false),
                    const SizedBox(height: 6),
                    _statRow(context, 'Captures Noirs', '+$blackCaptures', false),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: onNewGame,
                  style: TextButton.styleFrom(
                    backgroundColor: FanoronaColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'NOUVELLE PARTIE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statRow(BuildContext context, String label, String value, bool highlight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: highlight ? FanoronaColors.gold : FanoronaColors.textPrimary,
            fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}