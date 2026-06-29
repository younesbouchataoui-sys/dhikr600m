import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/local_data_source.dart';
import 'data/repositories/quran_repository_impl.dart';
import 'presentation/bloc/quran_cubit.dart';
import 'presentation/bloc/theme_cubit.dart';
import 'presentation/bloc/quiz_cubit.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/splash_screen.dart';

import 'package:just_audio_background/just_audio_background.dart';
import 'package:hijri/hijri_calendar.dart';
import 'core/services/localization_service.dart';

import 'core/services/ambient_sound_service.dart';
import 'core/services/notification_service.dart';

import 'package:flutter_native_splash/flutter_native_splash.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
      androidNotificationChannelName: 'Audio playback',
      androidNotificationOngoing: true,
      androidNotificationIcon: 'mipmap/ic_launcher',
    ).timeout(const Duration(seconds: 3));
  } catch (e) {
    print('Error initializing JustAudioBackground: $e');
  }
  
  try {
    await LocalizationService.instance.init().timeout(const Duration(seconds: 2));
    await NotificationService.instance.init().timeout(const Duration(seconds: 2));
    await NotificationService.instance.scheduleSmartNotifications();
    HijriCalendar.setLocal('ar');
  } catch (e) {
    print('Error initializing services: $e');
  }

  try {
    await AmbientSoundService.instance.init().timeout(const Duration(seconds: 2));
  } catch (e) {
    print('Error initializing AmbientSoundService: $e');
  }
  
  runApp(const DhikrApp());
  FlutterNativeSplash.remove();
}

class DhikrApp extends StatelessWidget {
  const DhikrApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Basic Dependency Injection setup
    final localDataSource = LocalDataSourceImpl();
    final quranRepository = QuranRepositoryImpl(localDataSource: localDataSource);

    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (context) => ThemeCubit()),
        BlocProvider<QuranCubit>(create: (context) => QuranCubit(quranRepository)..loadData()),
        BlocProvider<QuizCubit>(create: (context) => QuizCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'ذكرى',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getTheme(themeState.themeType, fontFamily: themeState.fontFamily),
            // Arabic Localization
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('ar', 'SA'), // Arabic
            ],
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
