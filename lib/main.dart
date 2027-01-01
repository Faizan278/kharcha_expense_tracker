import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/expense_store.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(KharchaApp(store: ExpenseStore(prefs)));
}

class KharchaApp extends StatelessWidget {
  const KharchaApp({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0F766E);
    return MaterialApp(
      title: 'Kharcha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme:
          ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      home: HomeScreen(store: store),
    );
  }
}
