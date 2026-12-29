import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundManager extends ChangeNotifier {
  // ⚠️ THIS IS THE CRITICAL LINE THAT WAS MISSING ⚠️
  static final SoundManager instance = SoundManager._();
  SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  
  bool _isMuted = false;
  double _sfxVolume = 0.7;
  double _bgmVolume = 0.4;

  bool get isMuted => _isMuted;

  Future<void> initialize() async {
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(_bgmVolume);
    await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    await _sfxPlayer.setVolume(_sfxVolume);
  }

  Future<void> playBackgroundMusic() async {
    if (_isMuted) return;
    await _bgmPlayer.play(AssetSource('sounds/bgm_menu.mp3'));
  }

  Future<void> pauseBackgroundMusic() async {
    await _bgmPlayer.pause();
  }

  Future<void> resumeBackgroundMusic() async {
    if (!_isMuted) await _bgmPlayer.resume();
  }

  Future<void> playPiecePlacement(bool isX) async {
    if (_isMuted) return;
    final soundFile = isX ? 'sfx_place_x.mp3' : 'sfx_place_o.mp3';
    await _sfxPlayer.play(AssetSource('sounds/$soundFile'));
  }

  Future<void> playPieceSelection(bool isX) async {
    if (_isMuted) return;
    final soundFile = isX ? 'sfx_select_x.mp3' : 'sfx_select_o.mp3';
    await _sfxPlayer.play(AssetSource('sounds/$soundFile'));
  }

  Future<void> playWinSound(bool isX) async {
    if (_isMuted) return;
    final soundFile = isX ? 'sfx_x_wins.mp3' : 'sfx_o_wins.mp3';
    await _sfxPlayer.play(AssetSource('sounds/$soundFile'));
  }

  Future<void> playConfetti() async {
    if (_isMuted) return;
    await _sfxPlayer.play(AssetSource('sounds/sfx_confetti.mp3'));
  }

  Future<void> playButtonPress() async {
    if (_isMuted) return;
    await _sfxPlayer.play(AssetSource('sounds/sfx_button_click.mp3'));
  }

  Future<void> playInvalidMove() async {
    if (_isMuted) return;
    await _sfxPlayer.play(AssetSource('sounds/sfx_invalid.mp3'));
  }

  Future<void> playGameReset() async {
    if (_isMuted) return;
    await _sfxPlayer.play(AssetSource('sounds/sfx_reset.mp3'));
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    if (_isMuted) {
      await _sfxPlayer.pause();
      await _bgmPlayer.pause();
    } else {
      await _bgmPlayer.resume();
    }
    notifyListeners();
  }

  Future<void> dispose() async {
    await _bgmPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}