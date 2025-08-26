import 'package:currency_app/screens/auth_page.dart';
import 'package:currency_app/theme/main_theme.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:currency_app/screens/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  await Hive.initFlutter();
  await Hive.openBox('myBox');

  runApp(const CurrencyConventerApp());
}

class CurrencyConventerApp extends StatelessWidget {
  const CurrencyConventerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final box = Hive.box('myBox');
    final session = supabase.auth.currentSession ?? box.get('session');
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: session != null ? const Home() : const AuthPage(),
      routes: {
        '/auth': (context) => const AuthPage(),
        '/home': (context) => const Home(),
      },
    );
  }
}
