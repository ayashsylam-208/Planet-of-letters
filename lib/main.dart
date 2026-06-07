import 'package:flutter/material.dart';
import 'app/app.dart';
import 'services/sound_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SoundService.startBackgroundMusic();
  runApp(const App());
}
