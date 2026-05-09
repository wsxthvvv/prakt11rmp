import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:prakt11_chat_app/firebase_options.dart';
import 'package:prakt11_chat_app/screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;

  final opts = DefaultFirebaseOptions.currentPlatform;
  final hasPlaceholder =
      opts.apiKey.startsWith('PASTE_') || opts.projectId.startsWith('PASTE_');

  if (hasPlaceholder) {
    initError =
        'В lib/firebase_options.dart всё ещё стоят заглушки PASTE_*. '
        'Выполните в папке проекта: flutterfire configure (после firebase login) '
        'или вставьте реальные apiKey / projectId / appId из Firebase Console → '
        'Project settings → ваше Web-приложение → SDK setup and configuration.';
  } else {
    try {
      await Firebase.initializeApp(options: opts);
      if (kIsWeb) {
        FirebaseFirestore.instance.settings = const Settings(
          persistenceEnabled: false,
          webExperimentalForceLongPolling: true,
        );
      }
    } catch (e, stackTrace) {
      initError = e.toString();
      debugPrint('Firebase.initializeApp failed: $e\n$stackTrace');
    }
  }

  runApp(MessengerApp(initError: initError));
}

class MessengerApp extends StatelessWidget {
  const MessengerApp({super.key, this.initError});

  final String? initError;

  @override
  Widget build(BuildContext context) {
    const pistachioDark = Color(0xFF4A7C59);
    const pistachioLight = Color(0xFFE8F4EA);
    const pistachioMuted = Color(0xFFB8D9BF);
    const softPink = Color(0xFFF5D6E4);
    const softPinkDark = Color(0xFFE8B8CE);
    const creamBackground = Color(0xFFFFF8FB);
    const borderTone = Color(0xFFD4B8C4);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Chat',
      theme: ThemeData(
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: pistachioDark,
          onPrimary: Colors.white,
          primaryContainer: pistachioLight,
          onPrimaryContainer: Color(0xFF1E3D26),
          secondary: softPinkDark,
          onSecondary: Color(0xFF3A2430),
          secondaryContainer: Color(0xFFFFE8F2),
          onSecondaryContainer: Color(0xFF4A3040),
          tertiary: pistachioMuted,
          onTertiary: Color(0xFF1E3D26),
          error: Color(0xFFB3261E),
          onError: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF2F2730),
          surfaceContainerHighest: Color(0xFFF0E8EC),
        ),
        scaffoldBackgroundColor: creamBackground,
        dividerColor: borderTone.withValues(alpha: 0.6),
        appBarTheme: const AppBarTheme(
          backgroundColor: softPink,
          foregroundColor: Color(0xFF3A2B33),
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: Color(0xFF3A2B33),
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
          iconTheme: IconThemeData(color: pistachioDark),
          actionsIconTheme: IconThemeData(color: pistachioDark),
          centerTitle: true,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: pistachioDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: pistachioDark,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: borderTone),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFFFF6FA),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderTone),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: pistachioDark, width: 1.5),
          ),
        ),
        useMaterial3: true,
      ),
      home: initError == null
          ? const AuthGate()
          : _StartupErrorScreen(errorText: initError!),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.errorText});

  final String errorText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 44),
                  const SizedBox(height: 12),
                  Text(
                    'Не удалось запустить Firebase',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kIsWeb
                        ? 'Заполните lib/firebase_options.dart реальными данными Web-приложения или выполните: dart pub global activate flutterfire_cli → flutterfire configure (файл перезапишется автоматически).'
                        : 'Проверьте lib/firebase_options.dart, интернет и настройки Firebase.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    errorText,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
