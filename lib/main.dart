import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'views/login_view.dart';
import 'views/home_view.dart';
import 'views/register_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: MovieApp()));
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  static const Color _backgroundColor = Color(0xFF15171E);
  static const Color _surfaceColor = Color(0xFF1E212B);
  static const Color _accentColor = Color(0xFFF5C518);
  static const Color _secondaryTextColor = Color(0xFFA0A5B1);

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = Theme.of(context).textTheme;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'kino',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _accentColor,
          brightness: Brightness.dark,
          surface: _surfaceColor,
          primary: _accentColor,
          secondary: _accentColor,
          onPrimary: _backgroundColor,
          onSecondary: _backgroundColor,
          onSurface: Colors.white,
          surfaceContainerHighest: _surfaceColor,
        ),
        textTheme: GoogleFonts.interTextTheme(baseTextTheme).copyWith(
          bodyLarge: GoogleFonts.inter(color: Colors.white),
          bodyMedium: GoogleFonts.inter(color: Colors.white),
          titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w700, color: Colors.white),
          titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Colors.white,
        ),
        chipTheme: const ChipThemeData(
          backgroundColor: _surfaceColor,
          selectedColor: _accentColor,
          disabledColor: _surfaceColor,
          side: BorderSide(color: Color(0xFF374151)),
        ),
        cardColor: _surfaceColor,
        dividerColor: _secondaryTextColor,
      ),
      routes: {
        '/login': (_) => const LoginView(),
        '/register': (_) => const RegisterView(),
      },
      home: const HomeView(),
    );
  }
}
