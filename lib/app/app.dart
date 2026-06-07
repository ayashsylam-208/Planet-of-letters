import 'package:flutter/material.dart';
import 'theme.dart';
import '../screens/galaxy_home_screen.dart';
import '../screens/numbers_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Planet of Letters',
      theme: buildAppTheme(),
      home: const GalaxyHomeScreen(),
      routes: {'/numbers': (_) => const NumbersScreen()},
    );
  }
}
