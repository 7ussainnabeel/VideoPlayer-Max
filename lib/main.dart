import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'constants/styles.dart';
import 'providers/media_library_manager.dart';
import 'providers/playback_manager.dart';
import 'screens/main_shell.dart';

import 'screens/pin_lock_screen.dart';

import 'package:audio_service/audio_service.dart';
import 'providers/audio_handler.dart';
import 'providers/carplay_manager.dart';

late AudioHandler audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize CarPlay MethodChannel
  CarPlayManager.init();
  
  // Initialize AudioService for lock screen and background controls
  audioHandler = await AudioService.init(
    builder: () => VideoPlayerMaxAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.multimedia.player.channel.audio',
      androidNotificationChannelName: 'VideoPlayer Max Playback',
      androidNotificationOngoing: true,
      androidShowNotificationBadge: true,
    ),
  );
  
  // Lock orientation to portrait (standard for this layout)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MediaLibraryManager()),
        ChangeNotifierProvider(create: (_) => PlaybackManager()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Backgrounded - trigger security lock
      Provider.of<MediaLibraryManager>(context, listen: false).lockApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MediaLibraryManager>(
      builder: (context, libraryManager, child) {
        return MaterialApp(
          title: 'VideoPlayer Max',
          debugShowCheckedModeBanner: false,
          themeMode: libraryManager.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppStyles.primaryRed,
              primary: AppStyles.primaryRed,
              brightness: Brightness.light,
            ),
            cupertinoOverrideTheme: const CupertinoThemeData(
              brightness: Brightness.light,
              primaryColor: AppStyles.primaryRed,
            ),
            scaffoldBackgroundColor: const Color(0xFFF2F2F7),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF9F9F9),
              foregroundColor: Color(0xFF000000),
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0.5,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              indicatorColor: AppStyles.primaryRed.withValues(alpha: 0.14),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: AppStyles.primaryRed);
                }
                return const IconThemeData(color: Color(0xFF6C6C70));
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppStyles.primaryRed,
                  );
                }
                return const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6C6C70),
                );
              }),
            ),
            sliderTheme: SliderThemeData(
              activeTrackColor: AppStyles.primaryRed,
              thumbColor: AppStyles.primaryRed,
              overlayColor: AppStyles.primaryRed.withValues(alpha: 0.12),
              trackHeight: 3.0,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppStyles.primaryRed,
              primary: AppStyles.primaryRed,
              brightness: Brightness.dark,
            ),
            cupertinoOverrideTheme: const CupertinoThemeData(
              brightness: Brightness.dark,
              primaryColor: AppStyles.primaryRed,
            ),
            scaffoldBackgroundColor: const Color(0xFF000000),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1C1C1E),
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0.5,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: const Color(0xFF1C1C1E),
              surfaceTintColor: Colors.transparent,
              indicatorColor: AppStyles.primaryRed.withValues(alpha: 0.2),
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: AppStyles.primaryRed);
                }
                return const IconThemeData(color: Color(0xFF8E8E93));
              }),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppStyles.primaryRed,
                  );
                }
                return const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8E8E93),
                );
              }),
            ),
            sliderTheme: SliderThemeData(
              activeTrackColor: AppStyles.primaryRed,
              thumbColor: AppStyles.primaryRed,
              overlayColor: AppStyles.primaryRed.withValues(alpha: 0.12),
              trackHeight: 3.0,
            ),
          ),
          home: libraryManager.isAppLocked
              ? const PinLockScreen()
              : const MainShell(),
        );
      },
    );
  }
}
