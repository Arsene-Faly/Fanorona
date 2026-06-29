// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'game/game_state.dart';
import 'theme/fanorona_theme.dart';
import 'ui/screens/main_menu.dart';
import 'services/music_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser la musique APRÈS binding
  await MusicService().init();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0F0A05),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const FanoronaApp());
}

class FanoronaApp extends StatelessWidget {
  const FanoronaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameState()..newGame(),
      child: MaterialApp(
        title: 'Fanorona',
        debugShowCheckedModeBanner: false,
        theme: FanoronaTheme.theme,
        home: const MainMenu(),
      ),
    );
  }
}