// lib/services/music_service.dart

import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';

class MusicService {
  static final MusicService _instance = MusicService._internal();
  factory MusicService() => _instance;
  MusicService._internal();

  AudioPlayer? _musicPlayer;
  bool _isEnabled = true;
  String? _currentTrack;

  bool get isEnabled => _isEnabled;

  Future<void> init() async {
    _musicPlayer = AudioPlayer();
    await _musicPlayer?.setVolume(0.4);
    if (kDebugMode) print('✅ MusicService initialisé');
  }

  Future<void> playMenuMusic() async {
    if (!_isEnabled) return;
    
    // FORCER le rechargement même si c'est le même nom
    _currentTrack = null;
    
    try {
      _currentTrack = 'menu';
      await _musicPlayer?.stop();
      await _musicPlayer?.setAsset('assets/music/menu_music.mp3');
      await _musicPlayer?.setLoopMode(LoopMode.one);
      await _musicPlayer?.play();
      if (kDebugMode) print('🎵 NOUVELLE Musique MENU en cours');
    } catch (e) {
      if (kDebugMode) print('❌ Erreur menu: $e');
    }
  }

  Future<void> playGameMusic() async {
    if (!_isEnabled) return;
    
    // FORCER le rechargement même si c'est le même nom
    _currentTrack = null;
    
    try {
      _currentTrack = 'game';
      await _musicPlayer?.stop();
      await _musicPlayer?.setAsset('assets/music/game_music.mp3');
      await _musicPlayer?.setLoopMode(LoopMode.one);
      await _musicPlayer?.play();
      if (kDebugMode) print('🎵 NOUVELLE Musique JEU en cours');
    } catch (e) {
      if (kDebugMode) print('❌ Erreur jeu: $e');
    }
  }

  Future<void> stop() async {
    await _musicPlayer?.stop();
    _currentTrack = null;
  }

  Future<void> resume() async {
    if (_isEnabled && _currentTrack != null) {
      await _musicPlayer?.play();
    }
  }

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    if (!enabled) {
      _musicPlayer?.stop();
      _currentTrack = null;
    }
  }

  void dispose() {
    _musicPlayer?.dispose();
  }
}