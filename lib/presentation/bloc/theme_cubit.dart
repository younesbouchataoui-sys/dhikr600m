import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';

class ThemeState {
  final ThemeType themeType;
  final String fontFamily;
  final double fontSize;
  final bool isAdaptive;
  final ThemeType preferredLightTheme;
  final ThemeType preferredDarkTheme;

  ThemeState({
    required this.themeType,
    required this.fontFamily,
    required this.fontSize,
    required this.isAdaptive,
    required this.preferredLightTheme,
    required this.preferredDarkTheme,
  });

  ThemeState copyWith({
    ThemeType? themeType,
    String? fontFamily,
    double? fontSize,
    bool? isAdaptive,
    ThemeType? preferredLightTheme,
    ThemeType? preferredDarkTheme,
  }) {
    return ThemeState(
      themeType: themeType ?? this.themeType,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      isAdaptive: isAdaptive ?? this.isAdaptive,
      preferredLightTheme: preferredLightTheme ?? this.preferredLightTheme,
      preferredDarkTheme: preferredDarkTheme ?? this.preferredDarkTheme,
    );
  }
}

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(ThemeState(
    themeType: ThemeType.royalGold,
    fontFamily: 'Amiri',
    fontSize: 24.0,
    isAdaptive: false,
    preferredLightTheme: ThemeType.royalGold,
    preferredDarkTheme: ThemeType.oledNight,
  )) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('theme_index') ?? ThemeType.royalGold.index;
    final font = prefs.getString('font_family') ?? 'Amiri';
    final fSize = prefs.getDouble('font_size') ?? 24.0;
    final adaptive = prefs.getBool('is_adaptive') ?? false;
    final lightIndex = prefs.getInt('pref_light_index') ?? ThemeType.royalGold.index;
    final darkIndex = prefs.getInt('pref_dark_index') ?? ThemeType.oledNight.index;

    // Safety bounds check
    final safeThemeIndex = themeIndex < ThemeType.values.length ? themeIndex : 0;
    final safeLightIndex = lightIndex < ThemeType.values.length ? lightIndex : 0;
    final safeDarkIndex = darkIndex < ThemeType.values.length ? darkIndex : 1;

    ThemeType activeTheme = ThemeType.values[safeThemeIndex];
    final prefLight = ThemeType.values[safeLightIndex];
    final prefDark = ThemeType.values[safeDarkIndex];

    if (adaptive) {
      activeTheme = await _calculateAdaptiveTheme(prefLight, prefDark);
    }

    emit(ThemeState(
      themeType: activeTheme,
      fontFamily: font,
      fontSize: fSize,
      isAdaptive: adaptive,
      preferredLightTheme: prefLight,
      preferredDarkTheme: prefDark,
    ));
  }

  Future<ThemeType> _calculateAdaptiveTheme(ThemeType lightTheme, ThemeType darkTheme) async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('cached_latitude');
    final lon = prefs.getDouble('cached_longitude');

    if (lat == null || lon == null) {
      return lightTheme; // Fallback to light theme if no location cached yet
    }

    try {
      final coordinates = Coordinates(lat, lon);
      final params = CalculationMethod.muslim_world_league.getParameters();
      final prayerTimes = PrayerTimes(coordinates, DateComponents.from(DateTime.now()), params);
      
      final now = DateTime.now();
      final sunrise = prayerTimes.sunrise;
      final sunset = prayerTimes.maghrib;

      if (now.isAfter(sunset) || now.isBefore(sunrise)) {
        return darkTheme;
      } else {
        return lightTheme;
      }
    } catch (_) {
      return lightTheme;
    }
  }

  void changeTheme(ThemeType theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_index', theme.index);
    
    final isDark = theme == ThemeType.oledNight || theme == ThemeType.softNavy;
    if (isDark) {
      await prefs.setInt('pref_dark_index', theme.index);
      emit(state.copyWith(themeType: theme, preferredDarkTheme: theme));
    } else {
      await prefs.setInt('pref_light_index', theme.index);
      emit(state.copyWith(themeType: theme, preferredLightTheme: theme));
    }
  }

  void changeFontFamily(String font) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('font_family', font);
    emit(state.copyWith(fontFamily: font));
  }

  Future<void> changeFont(String newFont) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('font_family', newFont);
    emit(state.copyWith(fontFamily: newFont));
  }

  Future<void> changeFontSize(double newSize) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', newSize);
    emit(state.copyWith(fontSize: newSize));
  }

  void toggleAdaptiveTheme(bool active) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_adaptive', active);
    
    ThemeType activeTheme = state.themeType;
    if (active) {
      activeTheme = await _calculateAdaptiveTheme(state.preferredLightTheme, state.preferredDarkTheme);
    }
    
    emit(state.copyWith(isAdaptive: active, themeType: activeTheme));
  }
}
