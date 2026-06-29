import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/theme_cubit.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../../core/services/localization_service.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pageFlipSfx = true;
  bool _khatmaReminderEnabled = false;
  String _khatmaReminderTime = '08:00';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pageFlipSfx = prefs.getBool('page_flip_sfx') ?? true;
      _khatmaReminderEnabled = prefs.getBool('khatma_reminder_enabled') ?? false;
      _khatmaReminderTime = prefs.getString('khatma_reminder_time') ?? '08:00';
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    }
    
    setState(() {
      if (key == 'page_flip_sfx') _pageFlipSfx = value;
      if (key == 'khatma_reminder_enabled') {
        _khatmaReminderEnabled = value;
        _updateReminder();
      }
      if (key == 'khatma_reminder_time') {
        _khatmaReminderTime = value;
        if (_khatmaReminderEnabled) _updateReminder();
      }
    });
  }

  void _updateReminder() {
    if (_khatmaReminderEnabled) {
      final parts = _khatmaReminderTime.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      NotificationService.instance.scheduleDailyReminder(h, m);
    } else {
      NotificationService.instance.cancelReminder();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          context.translate('settings'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Amiri'),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.primaryColor.withValues(alpha: 0.05),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
            : BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, themeState) {
                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Section 1: Language & Translations
                      _buildSectionHeader(context.translate('language')),
                      
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                context.translate('language'),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: LocalizationService.instance.currentLanguageCode,
                                decoration: InputDecoration(
                                  fillColor: theme.cardColor.withValues(alpha: 0.5),
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: theme.primaryColor.withValues(alpha: 0.2)),
                                  ),
                                ),
                                isExpanded: true,
                                items: const [
                                  DropdownMenuItem(value: 'ar', child: Text('العربية (Arabic)')),
                                  DropdownMenuItem(value: 'en', child: Text('English')),
                                  DropdownMenuItem(value: 'fr', child: Text('Français (French)')),
                                  DropdownMenuItem(value: 'tr', child: Text('Türkçe (Turkish)')),
                                  DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                                  DropdownMenuItem(value: 'ur', child: Text('اردو (Urdu)')),
                                ],
                                onChanged: (val) async {
                                  if (val != null) {
                                    await LocalizationService.instance.changeLanguage(val);
                                    setState(() {});
                                    if (mounted) {
                                      // Trigger rebuild
                                      context.read<ThemeCubit>().changeTheme(themeState.themeType);
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Section 2: Appearance & Fonts
                      _buildSectionHeader(context.translate('appearance_fonts')),
                      
                      // Font selector card
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          isOrnate: true,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                context.translate('quran_font'),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              
                              Row(
                                children: [
                                  _buildFontButton(context, 'أميري', 'Amiri', themeState.fontFamily),
                                  _buildFontButton(context, 'عثماني', 'Uthmanic', themeState.fontFamily),
                                  _buildFontButton(context, 'أردو', 'IndoPak', themeState.fontFamily),
                                ],
                              ),
                              const SizedBox(height: 16),
                              
                              // Live Font Preview
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                                decoration: BoxDecoration(
                                  color: theme.primaryColor.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.1)),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '${context.translate('font_preview')}:',
                                      style: theme.textTheme.bodySmall?.copyWith(color: theme.primaryColor.withValues(alpha: 0.6)),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ\nالْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
                                      style: TextStyle(
                                        fontFamily: themeState.fontFamily,
                                        fontSize: themeState.fontSize,
                                        height: 1.8,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(Icons.text_decrease, color: theme.primaryColor),
                                  Expanded(
                                    child: Slider(
                                      value: themeState.fontSize,
                                      min: 16.0,
                                      max: 48.0,
                                      divisions: 16,
                                      activeColor: theme.primaryColor,
                                      onChanged: (val) {
                                        context.read<ThemeCubit>().changeFontSize(val);
                                      },
                                    ),
                                  ),
                                  Icon(Icons.text_increase, color: theme.primaryColor),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Adaptive theme settings card
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              SwitchListTile.adaptive(
                                title: Text(
                                  context.translate('adaptive_theme'),
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  context.translate('adaptive_theme_desc'),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                value: themeState.isAdaptive,
                                activeColor: const Color(0xFFD4AF37),
                                onChanged: (val) {
                                  context.read<ThemeCubit>().toggleAdaptiveTheme(val);
                                },
                              ),
                              if (!themeState.isAdaptive) ...[
                                const Divider(height: 24),
                                Text(
                                  context.translate('manual_themes'),
                                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: ThemeType.values.map((type) {
                                    final isSelected = themeState.themeType == type;
                                    String label = '';
                                    switch (type) {
                                      case ThemeType.royalGold:
                                        label = 'الذهبي الملكي';
                                        break;
                                      case ThemeType.royalEmerald:
                                        label = 'الزمردي الملكي';
                                        break;
                                      case ThemeType.vintageSepia:
                                        label = 'ورق البردي';
                                        break;
                                      case ThemeType.neutralGrey:
                                        label = 'الرمادي المحايد';
                                        break;
                                      case ThemeType.softNavy:
                                        label = 'الكحلي الهادئ';
                                        break;
                                      case ThemeType.oledNight:
                                        label = 'الأسود الحالك';
                                        break;
                                    }
                                    return ChoiceChip(
                                      label: Text(label),
                                      selected: isSelected,
                                      selectedColor: theme.primaryColor.withValues(alpha: 0.25),
                                      onSelected: (selected) {
                                        if (selected) {
                                          context.read<ThemeCubit>().changeTheme(type);
                                        }
                                      },
                                    );
                                  }).toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // Section 3: Audio Settings
                      _buildSectionHeader(context.translate('play_audio')),

                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                context.translate('choose_reciter'),
                                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: AudioService.instance.currentReciter,
                                decoration: InputDecoration(
                                  fillColor: theme.cardColor.withValues(alpha: 0.5),
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: theme.primaryColor.withValues(alpha: 0.2)),
                                  ),
                                ),
                                isExpanded: true,
                                items: AudioService.instance.reciters.entries.map((entry) {
                                  return DropdownMenuItem<String>(
                                    value: entry.key,
                                    child: Text(entry.value, style: const TextStyle(fontSize: 14)),
                                  );
                                }).toList(),
                                onChanged: (val) async {
                                  if (val != null) {
                                    await AudioService.instance.changeReciter(val);
                                    setState(() {});
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              SwitchListTile(
                                title: Text(
                                  'صوت تقليب الورق',
                                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'تشغيل مؤثر صوتي عند تقليب صفحات المصحف',
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                                ),
                                value: _pageFlipSfx,
                                onChanged: (val) {
                                  _saveSetting('page_flip_sfx', val);
                                },
                                activeColor: theme.primaryColor,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Section 4: Khatma Settings
                      _buildSectionHeader('إعدادات الختمة والتذكير'),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SwitchListTile(
                                title: Text(
                                  'تذكير الورد اليومي',
                                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
                                ),
                                subtitle: Text(
                                  'تلقي إشعار يومي لتذكيرك بمواصلة قراءة القرآن',
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                                ),
                                value: _khatmaReminderEnabled,
                                onChanged: (val) {
                                  _saveSetting('khatma_reminder_enabled', val);
                                },
                                activeColor: theme.primaryColor,
                                contentPadding: EdgeInsets.zero,
                              ),
                              if (_khatmaReminderEnabled) ...[
                                const Divider(),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text('وقت التذكير', style: theme.textTheme.bodyMedium),
                                  trailing: InkWell(
                                    onTap: () async {
                                      final parts = _khatmaReminderTime.split(':');
                                      final initialTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: initialTime,
                                      );
                                      if (picked != null) {
                                        final timeStr = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                                        _saveSetting('khatma_reminder_time', timeStr);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: theme.primaryColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                                      ),
                                      child: Text(
                                        _khatmaReminderTime.replaceAll('٠','0').replaceAll('١','1').replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5').replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9'),
                                        style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 12.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontButton(BuildContext context, String label, String font, String selectedFont) {
    final theme = Theme.of(context);
    final isSelected = font == selectedFont;

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? theme.primaryColor : theme.cardColor.withValues(alpha: 0.6),
            foregroundColor: isSelected ? Colors.white : theme.textTheme.bodyLarge?.color,
            elevation: isSelected ? 4 : 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isSelected ? const Color(0xFFD4AF37) : theme.primaryColor.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: () {
            context.read<ThemeCubit>().changeFontFamily(font);
          },
          child: Text(
            label,
            style: TextStyle(
              fontFamily: font,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
