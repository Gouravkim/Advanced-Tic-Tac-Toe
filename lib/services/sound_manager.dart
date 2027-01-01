import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Music, sound effects and haptics settings, saved on the device.
class SoundManager extends ChangeNotifier {
  static final SoundManager instance = SoundManager._();
  SoundManager._();

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  // its own player, so a piece sound does not cut an emote off
  final AudioPlayer _emotePlayer = AudioPlayer();

  bool musicOn = true;
  bool sfxOn = true;
  bool haptics = true;
  double musicVolume = 0.4;
  double sfxVolume = 0.7;

  bool get isMuted => !musicOn && !sfxOn;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    musicOn = prefs.getBool('musicOn') ?? true;
    sfxOn = prefs.getBool('sfxOn') ?? true;
    haptics = prefs.getBool('haptics') ?? true;
    musicVolume = prefs.getDouble('musicVolume') ?? 0.4;
    sfxVolume = prefs.getDouble('sfxVolume') ?? 0.7;
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(musicVolume);
    await _sfxPlayer.setReleaseMode(ReleaseMode.stop);
    await _sfxPlayer.setVolume(sfxVolume);
    await _emotePlayer.setReleaseMode(ReleaseMode.stop);
    await _emotePlayer.setVolume(sfxVolume);
    try {
      // on Android, don't let the emote and the other sounds stop each other
      await _emotePlayer.setAudioContext(AudioContext(
        android:
            const AudioContextAndroid(audioFocus: AndroidAudioFocus.none),
      ));
    } catch (e) {
      debugPrint('Audio context not supported: $e');
    }
    notifyListeners();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('musicOn', musicOn);
    await prefs.setBool('sfxOn', sfxOn);
    await prefs.setBool('haptics', haptics);
    await prefs.setDouble('musicVolume', musicVolume);
    await prefs.setDouble('sfxVolume', sfxVolume);
  }

  Future<void> playBackgroundMusic() async {
    if (!musicOn) return;
    await _bgmPlayer.play(AssetSource('sounds/bgm_menu.mp3'));
  }

  Future<void> pauseBackgroundMusic() => _bgmPlayer.pause();

  Future<void> resumeBackgroundMusic() async {
    if (!musicOn) return;
    // resume() does nothing if the music never started
    if (_bgmPlayer.state == PlayerState.paused) {
      await _bgmPlayer.resume();
    } else if (_bgmPlayer.state != PlayerState.playing) {
      await playBackgroundMusic();
    }
  }

  Future<void> setMusic(bool on) async {
    musicOn = on;
    await (on ? resumeBackgroundMusic() : _bgmPlayer.pause());
    await _save();
  }

  Future<void> setSfx(bool on) async {
    sfxOn = on;
    if (!on) {
      await _sfxPlayer.stop();
      await _emotePlayer.stop();
    }
    await _save();
  }

  Future<void> setHaptics(bool on) async {
    haptics = on;
    await _save();
  }

  Future<void> setMusicVolume(double value) async {
    musicVolume = value;
    await _bgmPlayer.setVolume(value);
    await _save();
  }

  Future<void> setSfxVolume(double value) async {
    sfxVolume = value;
    await _sfxPlayer.setVolume(value);
    await _emotePlayer.setVolume(value);
    await _save();
  }

  Future<void> toggleMute() async {
    final on = isMuted;
    await setMusic(on);
    await setSfx(on);
  }

  Future<void> _play(String file) async {
    if (!sfxOn) return;
    await _sfxPlayer.play(AssetSource('sounds/$file'));
  }

  Future<void> playEmote(String id) async {
    if (!sfxOn) return;
    try {
      await _emotePlayer.stop();
      await _emotePlayer.play(AssetSource('sounds/emote_$id.mp3'));
    } catch (e) {
      debugPrint('Emote sound failed: $e');
    }
  }

  /// A hero's voice; shares the emote player, so only one talks at a time.
  Future<void> playHero(String hero, String emotion) async {
    if (!sfxOn) return;
    try {
      await _emotePlayer.stop();
      await _emotePlayer.play(AssetSource('sounds/hero_${hero}_$emotion.mp3'));
    } catch (e) {
      debugPrint('Hero sound failed: $e');
    }
  }

  Future<void> stopEmote() => _emotePlayer.stop();

  Future<void> playPiecePlacement(bool isX) =>
      _play(isX ? 'sfx_place_x.mp3' : 'sfx_place_o.mp3');
  Future<void> playPieceSelection(bool isX) =>
      _play(isX ? 'sfx_select_x.mp3' : 'sfx_select_o.mp3');
  Future<void> playWinSound(bool isX) =>
      _play(isX ? 'sfx_x_wins.mp3' : 'sfx_o_wins.mp3');
  Future<void> playConfetti() => _play('sfx_confetti.mp3');
  Future<void> playButtonPress() => _play('sfx_select_x.mp3');
  Future<void> playInvalidMove() => _play('sfx_invalid.mp3');
  Future<void> playGameReset() => _play('sfx_reset.mp3');
}
