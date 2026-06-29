// lib/ui/screens/game_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game/game_state.dart';
import '../../models/game_constants.dart';
import '../../theme/fanorona_theme.dart';
import '../../services/sound_service.dart';
import '../../services/music_service.dart';
import '../widgets/board_widget.dart';
import '../widgets/player_card.dart';
import '../widgets/status_bar.dart';
import '../widgets/move_log.dart';
import '../widgets/rules_dialog.dart';
import '../widgets/victory_overlay.dart';
import 'main_menu.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Démarrer la musique du jeu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      MusicService().playGameMusic();
    });

    final orientation = MediaQuery.of(context).orientation;
    
    return Scaffold(
      backgroundColor: FanoronaColors.darkBg,
      body: orientation == Orientation.landscape
          ? const _LandscapeLayout()
          : const _PortraitLayout(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LAYOUT PAYSAGE - Plateau TRÈS GRAND
// ─────────────────────────────────────────────────────────────────────────────
class _LandscapeLayout extends StatelessWidget {
  const _LandscapeLayout();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();

    return Stack(
      children: [
        Row(
          children: [
            // Panneau gauche - ULTRA COMPACT
            Container(
              width: 80,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SuperCompactPlayerCard(
                    player: Player.white,
                    count: state.whiteCount,
                    captures: state.whiteCaptures,
                    isActive: state.currentPlayer == Player.white,
                    isChain: state.isChainCapture && state.currentPlayer == Player.white,
                  ),
                  const SizedBox(height: 10),
                  _SuperCompactPlayerCard(
                    player: Player.black,
                    count: state.blackCount,
                    captures: state.blackCaptures,
                    isActive: state.currentPlayer == Player.black,
                    isChain: state.isChainCapture && state.currentPlayer == Player.black,
                  ),
                  const SizedBox(height: 12),
                  _SuperCompactButtons(),
                  const SizedBox(height: 12),
                  // Bouton MENU pour retourner au menu principal
                  _SuperCompactBtn(
                    icon: Icons.menu,
                    color: FanoronaColors.textMuted,
                    onTap: () {
                      MusicService().stop();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const MainMenu()),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            // Plateau central - PREND TOUT L'ESPACE POSSIBLE
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                child: Column(
                  children: [
                    // Status bar très compacte
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: StatusBar(state: state),
                    ),
                    const SizedBox(height: 4),
                    // TRÈS GRAND PLATEAU
                    const Expanded(
                      flex: 6,
                      child: BoardWidget(),
                    ),
                    const SizedBox(height: 4),
                    // Petit historique
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: MoveLog(moves: state.moveLog),
                    ),
                  ],
                ),
              ),
            ),
            
            // Panneau droit - ULTRA COMPACT
            Container(
              width: 60,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: _SuperCompactLegend(),
            ),
          ],
        ),
        if (state.isGameOver)
          VictoryOverlay(
            winner: state.winner!,
            whitePieces: state.whiteCount,
            blackPieces: state.blackCount,
            whiteCaptures: state.whiteCaptures,
            blackCaptures: state.blackCaptures,
            onNewGame: () => state.newGame(),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPER COMPACT PLAYER CARD
// ─────────────────────────────────────────────────────────────────────────────
class _SuperCompactPlayerCard extends StatelessWidget {
  final Player player;
  final int count;
  final int captures;
  final bool isActive;
  final bool isChain;

  const _SuperCompactPlayerCard({
    required this.player,
    required this.count,
    required this.captures,
    required this.isActive,
    required this.isChain,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = player == Player.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isActive ? (isChain ? FanoronaColors.chainPurple : FanoronaColors.gold) : FanoronaColors.borderColor,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isWhite ? const Color(0xFFF5F0E8) : const Color(0xFF2A1F14),
              border: Border.all(color: isWhite ? const Color(0xFFBDB5A8) : const Color(0xFF4A3020), width: 1),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isActive ? FanoronaColors.gold : FanoronaColors.textDim,
            ),
          ),
          if (captures > 0)
            Text(
              '+$captures',
              style: const TextStyle(color: FanoronaColors.warningColor, fontSize: 7),
            ),
          if (isChain)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
              decoration: BoxDecoration(
                color: FanoronaColors.chainPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text(
                'C',
                style: TextStyle(color: FanoronaColors.chainPurple, fontSize: 6),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BOUTONS SUPER COMPACTS (avec sons)
// ─────────────────────────────────────────────────────────────────────────────
class _SuperCompactButtons extends StatelessWidget {
  const _SuperCompactButtons();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final sound = SoundService();

    return Column(
      children: [
        _SuperCompactBtn(
          icon: Icons.refresh,
          color: FanoronaColors.accent,
          onTap: () {
            sound.playClickSound();
            state.newGame();
          },
        ),
        const SizedBox(height: 6),
        if (state.isChainCapture)
          _SuperCompactBtn(
            icon: Icons.skip_next,
            color: FanoronaColors.accentGreen,
            onTap: () {
              sound.playClickSound();
              state.endChainCapture();
            },
          ),
        const SizedBox(height: 6),
        _SuperCompactBtn(
          icon: Icons.menu_book,
          color: FanoronaColors.textMuted,
          onTap: () {
            sound.playClickSound();
            RulesDialog.show(context);
          },
        ),
      ],
    );
  }
}

class _SuperCompactBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SuperCompactBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sound = SoundService();
    
    return GestureDetector(
      onTap: () {
        sound.playClickSound();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.6)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LÉGENDE SUPER COMPACTE
// ─────────────────────────────────────────────────────────────────────────────
class _SuperCompactLegend extends StatelessWidget {
  const _SuperCompactLegend();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: FanoronaColors.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('LÉGENDE', style: TextStyle(fontSize: 6)),
          const SizedBox(height: 4),
          _legendDot(const Color(0xAAFFD93D), 'D'),
          const SizedBox(height: 2),
          _legendDot(const Color(0xCCE74C3C), 'C'),
          const SizedBox(height: 2),
          _legendDot(const Color(0xFFC77DFF), 'Ch'),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 5, height: 5, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 2),
        Text(label, style: const TextStyle(color: FanoronaColors.textMuted, fontSize: 5)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PORTRAIT (fallback)
// ─────────────────────────────────────────────────────────────────────────────
class _PortraitLayout extends StatelessWidget {
  const _PortraitLayout();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final sound = SoundService();

    return SafeArea(
      child: Column(
        children: [
          const _Header(compact: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: _CompactPlayerCard(
                    player: Player.white,
                    count: state.whiteCount,
                    captures: state.whiteCaptures,
                    isActive: state.currentPlayer == Player.white,
                    isChain: state.isChainCapture && state.currentPlayer == Player.white,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CompactPlayerCard(
                    player: Player.black,
                    count: state.blackCount,
                    captures: state.blackCaptures,
                    isActive: state.currentPlayer == Player.black,
                    isChain: state.isChainCapture && state.currentPlayer == Player.black,
                  ),
                ),
              ],
            ),
          ),
          const Expanded(child: BoardWidget()),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: StatusBar(state: state),
          ),
          const _ActionButtons(horizontal: true),
          const SizedBox(height: 8),
          // Bouton MENU en portrait
          _FBtn(
            icon: Icons.menu,
            color: FanoronaColors.textMuted,
            onTap: () {
              sound.playClickSound();
              MusicService().stop();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainMenu()),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// COMPACT PLAYER CARD (pour portrait)
// ─────────────────────────────────────────────────────────────────────────────
class _CompactPlayerCard extends StatelessWidget {
  final Player player;
  final int count;
  final int captures;
  final bool isActive;
  final bool isChain;

  const _CompactPlayerCard({
    required this.player,
    required this.count,
    required this.captures,
    required this.isActive,
    required this.isChain,
  });

  @override
  Widget build(BuildContext context) {
    final isWhite = player == Player.white;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isActive ? (isChain ? FanoronaColors.chainPurple : FanoronaColors.gold) : FanoronaColors.borderColor,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isWhite ? const Color(0xFFF5F0E8) : const Color(0xFF2A1F14),
                  border: Border.all(color: isWhite ? const Color(0xFFBDB5A8) : const Color(0xFF4A3020), width: 1),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isWhite ? 'BLANCS' : 'NOIRS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isActive ? FanoronaColors.textPrimary : FanoronaColors.textDim,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isActive ? FanoronaColors.gold : FanoronaColors.textDim,
            ),
          ),
          if (captures > 0)
            Text(
              '+$captures',
              style: const TextStyle(color: FanoronaColors.warningColor, fontSize: 8),
            ),
          if (isChain)
            Container(
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: FanoronaColors.chainPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text(
                'CHAÎNE',
                style: TextStyle(color: FanoronaColors.chainPurple, fontSize: 6),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AUTRES WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final bool compact;
  const _Header({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: compact ? 8 : 12),
      child: Text(
        'FANORONA',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: compact ? 20 : 26),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final bool horizontal;
  const _ActionButtons({this.horizontal = false});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final sound = SoundService();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _FBtn(
          icon: Icons.refresh,
          color: FanoronaColors.accent,
          onTap: () {
            sound.playClickSound();
            state.newGame();
          },
        ),
        const SizedBox(width: 8),
        if (state.isChainCapture)
          _FBtn(
            icon: Icons.skip_next,
            color: FanoronaColors.accentGreen,
            onTap: () {
              sound.playClickSound();
              state.endChainCapture();
            },
          ),
        const SizedBox(width: 8),
        _FBtn(
          icon: Icons.menu_book,
          color: FanoronaColors.textMuted,
          onTap: () {
            sound.playClickSound();
            RulesDialog.show(context);
          },
        ),
      ],
    );
  }
}

class _FBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.6)),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }
}