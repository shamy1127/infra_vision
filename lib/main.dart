import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:infravision/providers/theme_provider.dart';
import 'package:infravision/theme.dart';
import 'package:infravision/nav.dart';
import 'firebase_options.dart';

/// The entry point of the InfraVision application.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("CRITICAL: Firebase initialization failed: $e");
  }

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Accessing the current theme mode
    final themeModeAsync = ref.watch(themeModeProvider);

    // WATCH: Listening to the router provider we defined in nav.dart
    // This is the "Auth Gate" heartbeat
    final router = ref.watch(routerProvider);

    return themeModeAsync.maybeWhen(
      data: (themeMode) => MaterialApp.router(
        title: 'InfraVision',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: themeMode,
        // FIXED: Using the reactive provider instead of a static reference
        // This ensures the app navigates back to Login on sign-out
        routerConfig: router,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
      // Splash/Loading state to prevent the "White Flash" during boot
      orElse: () => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFF121212), // InfraVision Brand Dark
          body: Center(
            child: CircularProgressIndicator(color: Color(0xFFFF9800)),
          ),
        ),
      ),
    );
  }
}
