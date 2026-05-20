import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:intl/intl.dart';

import 'screens/home_screen.dart';
import 'screens/fullscreen_photo_page.dart';
import 'providers/media_provider.dart';
import 'providers/settings_provider.dart';

const _intentChannel = MethodChannel('com.example.galeria_app/intent');
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'pl';
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  runApp(const ProviderScope(child: GaleriaApp()));
}

class GaleriaApp extends ConsumerStatefulWidget {
  const GaleriaApp({super.key});

  @override
  ConsumerState<GaleriaApp> createState() => _GaleriaAppState();
}

class _GaleriaAppState extends ConsumerState<GaleriaApp> {
  @override
  void initState() {
    super.initState();
    _intentChannel.setMethodCallHandler((call) async {
      if (call.method == 'onIntentReceived') {
        try {
          final payload = call.arguments as String;
          final Map<String, dynamic> data = jsonDecode(payload);
          final String? uri = data['uri'] as String?;
          if (uri != null && uri.isNotEmpty) {
            String maybeId = uri;
            if (uri.startsWith('content://')) {
              final parts = uri.split('/');
              maybeId = parts.isNotEmpty ? parts.last : uri;
            }
            final AssetEntity? asset = await AssetEntity.fromId(maybeId);
            if (asset != null && navigatorKey.currentState != null) {
              Future.delayed(const Duration(milliseconds: 120), () {
                navigatorKey.currentState!.push(
                  MaterialPageRoute(
                    builder: (_) => FullscreenPhotoPage(mediaEntities: [asset], initialIndex: 0),
                  ),
                );
              });
            }
          }
        } catch (_) {}
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Galeria',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: FlexThemeData.light(
        scheme: FlexScheme.custom,
        colors: const FlexSchemeColor(
          primary: Color(0xFF1976D2),
          secondary: Color(0xFF42A5F5),
          appBarColor: Color(0xFF1565C0),
          error: Color(0xFFD32F2F),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: FlexThemeData.dark(
        scheme: FlexScheme.custom,
        colors: const FlexSchemeColor(
          primary: Color(0xFF90CAF9),
          secondary: Color(0xFF64B5F6),
          appBarColor: Color(0xFF0D47A1),
          error: Color(0xFFEF5350),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      themeMode: settings.themeMode,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final photos = await Permission.photos.request();
    final videos = await Permission.videos.request();

    if (!photos.isGranted || !videos.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Galeria potrzebuje dostępu do zdjęć i filmów'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }

    await PhotoManager.setLog(true);
    ref.read(mediaProvider.notifier).loadMedia();

    if (mounted) {
      navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.photo_library_rounded, size: 80, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text('Galeria', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text('Ładowanie mediów...', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
