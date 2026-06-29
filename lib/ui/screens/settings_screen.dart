// lib/ui/screens/settings_screen.dart

import 'package:flutter/material.dart';
import '../../theme/fanorona_theme.dart';
import '../../services/sound_service.dart';
import '../../services/music_service.dart';
import 'main_menu.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Paramètres
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _vibrationsEnabled = true;
  int _aiDifficulty = 1;
  bool _showCoordinates = false;

  @override
  void initState() {
    super.initState();
    _soundEnabled = SoundService().isEnabled;
    _musicEnabled = MusicService().isEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FanoronaColors.darkBg,
      appBar: AppBar(
        title: const Text(
          'PARAMÈTRES',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 18,
            letterSpacing: 3,
            color: FanoronaColors.gold,
          ),
        ),
        backgroundColor: FanoronaColors.panelBg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: FanoronaColors.gold),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const MainMenu()),
            );
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SettingsSection(
                  title: 'AUDIO',
                  children: [
                    _SettingsSwitch(
                      label: 'Effets sonores',
                      icon: Icons.volume_up,
                      value: _soundEnabled,
                      onChanged: (val) {
                        setState(() => _soundEnabled = val);
                        SoundService().setEnabled(val);
                      },
                    ),
                    _SettingsSwitch(
                      label: 'Musique',
                      icon: Icons.music_note,
                      value: _musicEnabled,
                      onChanged: (val) {
                        setState(() => _musicEnabled = val);
                        MusicService().setEnabled(val);
                        if (val) {
                          MusicService().resume();
                        }
                      },
                    ),
                    _SettingsSwitch(
                      label: 'Vibrations',
                      icon: Icons.vibration,
                      value: _vibrationsEnabled,
                      onChanged: (val) => setState(() => _vibrationsEnabled = val),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                _SettingsSection(
                  title: 'JEU',
                  children: [
                    _SettingsDropdown(
                      label: 'Difficulté IA',
                      icon: Icons.computer,
                      value: _aiDifficulty,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Facile')),
                        DropdownMenuItem(value: 1, child: Text('Moyen')),
                        DropdownMenuItem(value: 2, child: Text('Difficile')),
                      ],
                      onChanged: (val) => setState(() => _aiDifficulty = val!),
                    ),
                    _SettingsSwitch(
                      label: 'Afficher coordonnées',
                      icon: Icons.grid_on,
                      value: _showCoordinates,
                      onChanged: (val) => setState(() => _showCoordinates = val),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                _SettingsSection(
                  title: 'INFORMATIONS',
                  children: [
                    _SettingsInfo(
                      label: 'Version',
                      value: '1.0.0',
                      icon: Icons.info_outline,
                    ),
                    _SettingsInfo(
                      label: 'Développeur',
                      value: 'Arsène developers',
                      icon: Icons.code,
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                GestureDetector(
                  onTap: () {
                    SoundService().playClickSound();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const MainMenu()),
                    );
                  },
                  child: Container(
                    width: 200,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: FanoronaColors.accent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Center(
                      child: Text(
                        'RETOUR AU MENU',
                        style: TextStyle(
                          fontFamily: 'serif',
                          color: Colors.white,
                          fontSize: 14,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Section de paramètres
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FanoronaColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'serif',
                color: FanoronaColors.gold,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ),
          const Divider(color: FanoronaColors.borderColor, height: 1),
          ...children,
        ],
      ),
    );
  }
}

// Switch de paramètre
class _SettingsSwitch extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitch({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: FanoronaColors.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: FanoronaColors.textPrimary, fontSize: 14),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: FanoronaColors.gold,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

// Dropdown de paramètre
class _SettingsDropdown extends StatelessWidget {
  final String label;
  final IconData icon;
  final int value;
  final List<DropdownMenuItem<int>> items;
  final ValueChanged<int?> onChanged;

  const _SettingsDropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: FanoronaColors.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: FanoronaColors.textPrimary, fontSize: 14),
            ),
          ),
          DropdownButton<int>(
            value: value,
            items: items,
            onChanged: onChanged,
            dropdownColor: FanoronaColors.panelBg2,
            style: const TextStyle(color: FanoronaColors.gold, fontSize: 13),
            underline: Container(),
            isDense: true,
          ),
        ],
      ),
    );
  }
}

// Info simple
class _SettingsInfo extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _SettingsInfo({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: FanoronaColors.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: FanoronaColors.textPrimary, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(color: FanoronaColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}