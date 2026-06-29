// lib/ui/screens/main_menu.dart

import 'package:flutter/material.dart';
import '../../theme/fanorona_theme.dart';
import '../../services/music_service.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class MainMenu extends StatelessWidget {
  const MainMenu({super.key});

  @override
  Widget build(BuildContext context) {
    // Démarrer la musique du menu
        WidgetsBinding.instance.addPostFrameCallback((_) {
      MusicService().playMenuMusic();
    });

    return Scaffold(
      backgroundColor: FanoronaColors.darkBg,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              FanoronaColors.darkBg,
              FanoronaColors.panelBg,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo / Titre
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [FanoronaColors.gold, FanoronaColors.goldLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ).createShader(bounds),
                      child: const Text(
                        'FANORONA',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 48,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Jeu national de Madagascar',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: FanoronaColors.textMuted,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    // Icônes de pions décoratifs
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PieceIcon(isWhite: true),
                        const SizedBox(width: 30),
                        _PieceIcon(isWhite: false),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Bouton JOUER
                    _MenuButton(
                      label: 'JOUER',
                      icon: Icons.play_arrow,
                      color: FanoronaColors.gold,
                      onTap: () {
                        MusicService().stop();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GameScreen()),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Bouton PARAMÈTRES
                    _MenuButton(
                      label: 'PARAMÈTRES',
                      icon: Icons.settings,
                      color: FanoronaColors.textMuted,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Bouton RÈGLES
                    _MenuButton(
                      label: 'RÈGLES',
                      icon: Icons.menu_book,
                      color: FanoronaColors.textMuted,
                      onTap: () {
                        _showRulesDialog(context);
                      },
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Version
                    const Text(
                      'Version 1.0.0',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 10,
                        color: FanoronaColors.textDim,
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  void _showRulesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const RulesDialogSimple(),
    );
  }
}

// Icône de pion décoratif
class _PieceIcon extends StatelessWidget {
  final bool isWhite;
  const _PieceIcon({required this.isWhite});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isWhite ? const Color(0xFFF5F0E8) : const Color(0xFF2A1F14),
        border: Border.all(
          color: isWhite ? const Color(0xFFBDB5A8) : const Color(0xFF4A3020),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(2, 3),
          ),
        ],
      ),
    );
  }
}

// Bouton de menu personnalisé
class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.15),
              color.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'serif',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 3,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Dialogue des règles simple
class RulesDialogSimple extends StatelessWidget {
  const RulesDialogSimple({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: FanoronaColors.panelBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: FanoronaColors.borderColor),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'RÈGLES DU FANORONA',
              style: TextStyle(
                fontFamily: 'serif',
                color: FanoronaColors.gold,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Divider(color: FanoronaColors.borderColor, height: 20),
            const SizedBox(height: 10),
            _ruleText('• Capture par poussée (Mivory)'),
            _ruleText('• Capture par traînée (Misintona)'),
            _ruleText('• Capture obligatoire'),
            _ruleText('• Chaîne de captures possible'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: FanoronaColors.accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('FERMER'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ruleText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: FanoronaColors.textPrimary,
          fontSize: 12,
        ),
      ),
    );
  }
}