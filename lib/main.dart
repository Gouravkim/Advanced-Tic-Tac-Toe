import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/sound_manager.dart';
import 'ui/royal_fx.dart';

// ⚠️ CRITICAL: You MUST import your GameStateService here! 
// Uncomment the line below and adjust the path to match your actual file location:
import 'services/game_state_service.dart'; // <-- CHANGE THIS PATH IF NEEDED

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    // 2. Provide GameStateService so home_screen.dart can find it
    ChangeNotifierProvider(
      create: (_) => GameStateService()..initialize(), // loads saved progress // <-- Ensure this matches your original service class name
      child: const AdvancedTicTacToeApp(),
    ),
  );

  // Start audio after the UI, so a slow or blocked sound can't stall startup.
  _startAudio();
}

Future<void> _startAudio() async {
  try {
    await SoundManager.instance.initialize();
    await SoundManager.instance.playBackgroundMusic();
  } catch (e) {
    debugPrint('Audio could not start: $e');
  }
}

class AdvancedTicTacToeApp extends StatelessWidget {
  const AdvancedTicTacToeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Advanced Tic-Tac-Toe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        pageTransitionsTheme: const PageTransitionsTheme(builders: {
          TargetPlatform.android: RoyalPageTransitions(),
          TargetPlatform.iOS: RoyalPageTransitions(),
          TargetPlatform.windows: RoyalPageTransitions(),
        }),
      ),
      home: const HomeScreen(),
    );
  }
}