import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:media_kit/media_kit.dart' show MediaKit;
import 'package:logging/logging.dart';
import 'package:material_3_expressive/foundations/theme/m3e_theme.dart';
import 'package:podku/l10n/app_localizations.dart';
import 'package:podku/offline_episodes/states/download_manager.dart';
import 'package:podku/player/states/audio_handler.dart';
import 'package:podku/player/states/player.dart';
import 'package:podku/router.dart';
import 'package:podku/server/client/client.dart';
import 'package:podku/server/states/server.dart';
import 'package:podku/utils.dart';
import 'package:podku/utils/colors.dart';
import 'package:podku/utils/fanny.dart';
import 'package:uuid/uuid.dart';
import 'package:podku/utils/views/components/legacy_material_bridge.dart';

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app. The client is generated from your server code
/// and is set up to connect to a Serverpod running on a local server on
/// the default port. You will need to modify this to connect to staging or
/// production servers.
/// In a larger app, you may want to use the dependency injection of your choice
/// instead of using a global client object. This is just a simple example.

Client get client => getIt.get<ServerCubit>().state.client!;

InternetConnectionStatus get connectionStatus => getIt.get<ServerCubit>().state.status;

bool get isOnline => connectionStatus == .connected || connectionStatus == .slow;

late final GoRouter _router;
final sessionId = Uuid().v4();
late final deviceName;

void main() async {
  Logger.root.level = kDebugMode ? Level.FINEST : Level.INFO;
  Logger.root.onRecord.listen((record) {
    debugPrint('[${record.loggerName}] ${record.level.name}: ${record.time}: ${record.message}');
    if (record.error != null) {
      debugPrint('Error: ${record.error}');
    }
    if (record.stackTrace != null) {
      debugPrintStack(stackTrace: record.stackTrace);
    }
  });

  WidgetsFlutterBinding.ensureInitialized();

  DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  if (kIsWeb) {
    deviceName = await deviceInfo.webBrowserInfo.then((value) => value.appName ?? 'Unknown browser');
  } else if (Platform.isAndroid) {
    deviceName = await deviceInfo.androidInfo.then((value) => value.name);
  } else {
    deviceName = sessionId;
  }

  // media_kit plays the episode videos
  MediaKit.ensureInitialized();

  // just_audio has no native linux implementation, use mpv through media_kit there
  if (!kIsWeb && Platform.isLinux) {
    JustAudioMediaKit.ensureInitialized(linux: true, windows: false);
  }

  final audioHandler = await AudioService.init(
    builder: () => PodkuAudioHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.github.lamarios.podku.audio',
      androidNotificationChannelName: 'Podku podcast',
      androidNotificationIcon: 'mipmap/ic_launcher',
      androidBrowsableRootExtras: {
        'android.media.browse.CONTENT_STYLE_BROWSABLE_HINT': 2, // grid
        'android.media.browse.CONTENT_STYLE_PLAYABLE_HINT': 1, // list
      },
    ),
  );
  getIt.registerSingleton(audioHandler);

  final ServerCubit serverCubit = ServerCubit(ServerState());
  getIt.registerSingleton(serverCubit);
  _router = router(serverCubit);

  if (!kIsWeb) {
    final downloadManager = DownloadManagerCubit(DownloadManagerState());
    getIt.registerSingleton(downloadManager);
  }

  // Fanny in-app flow runner (debug only, opened from the home app bar)
  if (kDebugMode) setupFanny(_router);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appBarTheme = AppBarThemeData(scrolledUnderElevation: 0, surfaceTintColor: Colors.transparent);
    final tabTheme = TabBarThemeData(dividerColor: Colors.transparent);
    ColorScheme darkColorScheme = .fromSeed(seedColor: appColor, brightness: Brightness.dark);
    ColorScheme lightColorScheme = .fromSeed(seedColor: appColor);

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        if (!kIsWeb) {
          darkColorScheme = darkDynamic?.copyWith(surface: darken(darkDynamic.surface, 0.3)) ?? darkColorScheme;
          lightColorScheme = lightDynamic?.copyWith(surface: lighten(lightDynamic.surface, 0.3)) ?? lightColorScheme;
        }
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => getIt.get<ServerCubit>()),
            BlocProvider(create: (context) => PlayerCubit(PlayerState())),
            if (!kIsWeb) BlocProvider(create: (context) => getIt.get<DownloadManagerCubit>()),
          ],

          child: MaterialApp.router(
            routerConfig: _router,
            debugShowCheckedModeBanner: false,
            // the generated AppLocalizations.localizationsDelegates registers flutter_localizations' delegates, which
            // only provide the legacy package:flutter/material.dart localizations, material_ui needs its own
            localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) {
              var m3eThemeData = M3EThemeData.fromMaterial(Theme.of(context));
              // MaterialApp already resolves light/dark and applies dynamic colors (with the adjusted surface), so
              // M3ETheme must only mirror it. autoTheming regenerates the dark scheme from the primary color and
              // dynamicColoring refetches the system colors, both drop the adjusted surface and break the match
              return M3ETheme(
                data: m3eThemeData,
                // some dependencies still use package:flutter/material.dart, the bridge gives them our theme and
                // localizations. Remove once they all migrated to material_ui
                child: LegacyMaterialBridge(child: child!),
              );
            },
            darkTheme: ThemeData(
              colorScheme: darkColorScheme,
              appBarTheme: appBarTheme.copyWith(backgroundColor: darkColorScheme.surface),
              tabBarTheme: tabTheme,
            ),
            themeMode: MediaQuery.platformBrightnessOf(context) == .dark ? .dark : .light,
            theme: ThemeData(
              colorScheme: lightColorScheme,
              appBarTheme: appBarTheme.copyWith(backgroundColor: lightColorScheme.surface),
              tabBarTheme: tabTheme,
            ),
          ),
        );
      },
    );
  }
}
