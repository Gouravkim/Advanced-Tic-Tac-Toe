import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/royal_fx.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  static const _wood = Color(0xFF6B4423);

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final sound = SoundManager.instance;

    return RoyalBackground(
      asset: 'assets/images/bg/quilt.webp',
      child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: kRoyal,
        foregroundColor: Colors.white,
        title: Text('SETTINGS', style: arenaText(24, color: kGold)),
      ),
      body: ListenableBuilder(
        listenable: sound,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _section('AUDIO & FEEDBACK', [
              _toggle('Music', sound.musicOn, sound.setMusic),
              _volume(sound.musicVolume, sound.musicOn, sound.setMusicVolume),
              _toggle('Sound effects', sound.sfxOn, sound.setSfx),
              _volume(sound.sfxVolume, sound.sfxOn, sound.setSfxVolume),
              _toggle('Vibration', sound.haptics, sound.setHaptics),
            ]),
            _section('PLAYER', [
              ListTile(
                title: Text(service.profile.name, style: arenaText(18)),
                subtitle: const Text('Tap to change your name',
                    style: TextStyle(color: Colors.white70)),
                trailing: const Icon(Icons.edit, color: kGold),
                onTap: () => _rename(context, service),
              ),
            ]),
            _section('MORE', [
              ListTile(
                title: Text('About', style: arenaText(18)),
                trailing: const Icon(Icons.info, color: kGold),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Advanced Tic-Tac-Toe',
                  applicationVersion: '1.0.0',
                ),
              ),
            ]),
            const SizedBox(height: 8),
            ArenaButton(
              width: double.infinity,
              height: 54,
              radius: 16,
              color: kGoldDark,
              onTap: () => Navigator.pop(context),
              child: Text('CLOSE', style: arenaText(22)),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _section(String title, List<Widget> children) => PopIn(
          child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(8),
        decoration: goldFramed(_wood),
        // Material lets the list tiles draw their tap effect on the panel
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              Text(title, style: arenaText(18, color: kGold)),
              ...children,
            ],
          ),
        ),
      ));

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        title: Text(label, style: arenaText(16)),
        value: value,
        onChanged: onChanged,
      );

  Widget _volume(double value, bool enabled, ValueChanged<double> onChanged) =>
      Slider(
        value: value,
        activeColor: kGold,
        onChanged: enabled ? onChanged : null,
      );

  Future<void> _rename(BuildContext context, GameStateService service) async {
    String text = service.profile.name;
    final name = await showRoyalDialog<String>(
      context,
      (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextFormField(
          initialValue: text,
          maxLength: 14,
          autofocus: true,
          onChanged: (v) => text = v,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, text.trim()),
              child: const Text('Save')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) await service.updateName(name);
  }
}
