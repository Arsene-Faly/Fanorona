// lib/services/sound_service.dart

import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  // Player séparé pour les sons (pas de conflit)
  final AudioPlayer _sfxPlayer = AudioPlayer();
  bool _isEnabled = true;

  bool get isEnabled => _isEnabled;

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
  }

  Future<void> _playSound(String asset) async {
    if (!_isEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.setAsset(asset);
      await _sfxPlayer.play();
    } catch (e) {
      if (kDebugMode) print('Erreur son $asset: $e');
    }
  }

  Future<void> playMoveSound() async => _playSound('assets/sounds/move.mp3');
  Future<void> playCaptureSound() async => _playSound('assets/sounds/capture.mp3');
  Future<void> playChainSound() async => _playSound('assets/sounds/chain.mp3');
  Future<void> playGameOverSound() async => _playSound('assets/sounds/game_over.mp3');
  Future<void> playClickSound() async => _playSound('assets/sounds/click.mp3');

  void dispose() {
    _sfxPlayer.dispose();
  }
}