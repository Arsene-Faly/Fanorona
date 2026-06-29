// lib/ui/widgets/player_card.dart

import 'package:flutter/material.dart';
import '../../models/game_constants.dart';
import '../../theme/fanorona_theme.dart';

class PlayerCard extends StatelessWidget {
  final Player player;
  final int pieceCount;
  final int captures;
  final bool isCurrentTurn;
  final bool isChainCapture;

  const PlayerCard({
    super.key,
    required this.player,
    required this.pieceCount,
    required this.captures,
    required this.isCurrentTurn,
    required this.isChainCapture,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = player == Player.white;
    final borderColor = isCurrentTurn
        ? (isChainCapture ? FanoronaColors.chainPurple : FanoronaColors.gold)
        : FanoronaColors.borderColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
          width: isCurrentTurn ? 1.5 : 1.0,
        ),
        boxShadow: isCurrentTurn
            ? [BoxShadow(color: borderColor.withOpacity(0.25), blurRadius: 8, spreadRadius: 1)]
            : [],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Turn indicator dot
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCurrentTurn ? FanoronaColors.gold : Colors.transparent,
              border: Border.all(
                color: isCurrentTurn ? FanoronaColors.gold : FanoronaColors.textDim,
                width: 1,
              ),
              boxShadow: isCurrentTurn
                  ? [BoxShadow(color: FanoronaColors.gold.withOpacity(0.6), blurRadius: 4)]
                  : [],
            ),
          ),
          const SizedBox(height: 8),

          // Piece avatar
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isWhite ? const Color(0xFFF5F0E8) : const Color(0xFF2A1F14),
              border: Border.all(
                color: isWhite ? const Color(0xFFBDB5A8) : const Color(0xFF4A3020),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(1, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Player name
          Text(
            isWhite ? 'BLANCS' : 'NOIRS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isCurrentTurn ? FanoronaColors.textPrimary : FanoronaColors.textDim,
            ),
          ),
          const SizedBox(height: 4),

          // Piece count
          Text(
            '$pieceCount',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 30,
              color: isCurrentTurn ? FanoronaColors.gold : FanoronaColors.textDim,
            ),
          ),

          const SizedBox(height: 4),
          Text(
            'pions',
            style: Theme.of(context).textTheme.labelSmall,
          ),

          if (captures > 0) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: FanoronaColors.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: FanoronaColors.accent.withOpacity(0.4)),
              ),
              child: Text(
                '+$captures cap.',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: FanoronaColors.warningColor,
                  fontSize: 9,
                ),
              ),
            ),
          ],

          // Chain capture indicator
          if (isCurrentTurn && isChainCapture) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: FanoronaColors.chainPurple.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: FanoronaColors.chainPurple.withOpacity(0.5)),
              ),
              child: Text(
                'CHAÎNE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: FanoronaColors.chainPurple,
                  fontSize: 8,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}