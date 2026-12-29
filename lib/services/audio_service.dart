import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class AudioService {
final AudioPlayer _audioPlayer = AudioPlayer();
bool _isMuted = false;

Future<void> playSound(String soundName) async {
    if (_isMuted) return;
    
    try {
      await _audioPlayer.play(AssetSource('sounds/$soundName.mp3')); // 👈 CHANGED AssetPlayer to AssetSource
    } catch (e) {
    print('Sound error: $e');
    }
}

Future<void> playWinSound() async {
    await playSound('win');
    HapticFeedback.heavyImpact();
}

Future<void> playPlaceSound() async {
    await playSound('place');
    HapticFeedback.lightImpact();
}

Future<void> playMoveSound() async {
    await playSound('move');
    HapticFeedback.mediumImpact();
}

Future<void> playCoinSound() async {
    await playSound('coin');
    HapticFeedback.selectionClick();
}

void toggleMute() {
    _isMuted = !_isMuted;
}

bool get isMuted => _isMuted;
}