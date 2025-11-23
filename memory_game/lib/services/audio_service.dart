import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

enum SoundType {
  flip,
  match,
  noMatch,
  win,
  gameOver,
  click,
  timer,
}

class AudioService {
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _effectsPlayer = AudioPlayer();
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  
  // Singleton pattern
  static final AudioService _instance = AudioService._internal();
  
  factory AudioService() {
    return _instance;
  }
  
  AudioService._internal() {
    _initAudio();
  }
  
  Future<void> _initAudio() async {
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
  }
  
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    if (!enabled) {
      _effectsPlayer.stop();
    }
  }
  
  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (enabled) {
      playBackgroundMusic();
    } else {
      _musicPlayer.pause();
    }
  }
  
  Future<void> playSound(SoundType type) async {
    if (!_soundEnabled) return;
    
    String assetPath;
    
    switch (type) {
      case SoundType.flip:
        assetPath = 'assets/audio/flip.mp3';
        break;
      case SoundType.match:
        assetPath = 'assets/audio/match.mp3';
        break;
      case SoundType.noMatch:
        assetPath = 'assets/audio/no_match.mp3';
        break;
      case SoundType.win:
        assetPath = 'assets/audio/win.mp3';
        break;
      case SoundType.gameOver:
        assetPath = 'assets/audio/game_over.mp3';
        break;
      case SoundType.click:
        assetPath = 'assets/audio/click.mp3';
        break;
      case SoundType.timer:
        assetPath = 'assets/audio/timer.mp3';
        break;
    }
    
    try {
      await _effectsPlayer.play(AssetSource(assetPath));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing sound: $e');
      }
    }
  }
  
  Future<void> playBackgroundMusic() async {
    if (!_musicEnabled) return;
    
    try {
      await _musicPlayer.play(AssetSource('assets/audio/background_music.mp3'));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing background music: $e');
      }
    }
  }
  
  Future<void> pauseBackgroundMusic() async {
    await _musicPlayer.pause();
  }
  
  Future<void> resumeBackgroundMusic() async {
    if (!_musicEnabled) return;
    await _musicPlayer.resume();
  }
  
  void vibrate() {
    HapticFeedback.mediumImpact();
  }
  
  void dispose() {
    _musicPlayer.dispose();
    _effectsPlayer.dispose();
  }
} 