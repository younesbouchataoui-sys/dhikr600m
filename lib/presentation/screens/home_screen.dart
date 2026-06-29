import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/theme_cubit.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/daily_ayah_card.dart';
import '../widgets/daily_inspiration_card.dart';
import '../widgets/interactive_dhikr_ring.dart';
import '../widgets/interactive_icon.dart';
import '../widgets/smart_wird_card.dart';
import 'mushaf_screen.dart';
import 'adhkar_screen.dart';
import 'index_screen.dart';
import 'search_screen.dart';
import 'quiz_screen.dart';
import '../bloc/quran_cubit.dart';
import 'ibnashir_overview_screen.dart';
import 'settings_screen.dart';
import '../../core/services/localization_service.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showHijri = true;
  int _quickDhikrCount = 0;

  static bool _isInitialLaunch = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _checkAutoResume();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _showHijri = prefs.getBool('show_hijri_calendar') ?? true;
      });
    }
  }

  Future<void> _toggleCalendar() async {
    final prefs = await SharedPreferences.getInstance();
    final newValue = !_showHijri;
    await prefs.setBool('show_hijri_calendar', newValue);
    setState(() {
      _showHijri = newValue;
    });
  }

  void _checkAutoResume() {
    if (_isInitialLaunch) {
      _isInitialLaunch = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final state = context.read<QuranCubit>().state;
        if (state is QuranLoaded && state.lastReadPage > 1) {
          Navigator.push(context, _createLuxuryRoute(const MushafScreen()));
        }
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  List<Color> _getDynamicBackgroundColors(ThemeData theme) {
    return [
      theme.scaffoldBackgroundColor,
      Color.lerp(theme.scaffoldBackgroundColor, theme.primaryColor, 0.15)!,
      theme.scaffoldBackgroundColor,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocListener<QuranCubit, QuranState>(
      listener: (context, state) {
        if (state is QuranLoaded && _isInitialLaunch) {
          _isInitialLaunch = false;
          if (state.lastReadPage > 1) {
            Navigator.push(context, _createLuxuryRoute(const MushafScreen()));
          }
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: _getDynamicBackgroundColors(theme),
            ),
          ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar: Greeting + Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.translate('app_title'), style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Amiri', color: theme.primaryColor)),
                      ],
                    ),
                    Row(
                      children: [
                        InteractiveIcon(
                          icon: Icons.settings_outlined,
                          onTap: () => _showSettingsDialog(context),
                        ),
                        const SizedBox(width: 8),
                        InteractiveIcon(
                          icon: Icons.palette_outlined,
                          onTap: () => _showThemeDialog(context),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),
                
                // Luxurious Dual Calendar & Prayer Hero
                GlassCard(
                  isOrnate: true,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Dual Calendar Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  HijriCalendar.now().toFormat("dd MMMM yyyy").replaceAll('٠','0').replaceAll('١','1').replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5').replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9'),
                                  style: theme.textTheme.headlineMedium?.copyWith(fontFamily: 'Amiri', fontWeight: FontWeight.bold, color: theme.primaryColor, height: 1.2),
                                ),
                                Text(
                                  DateFormat('dd MMMM yyyy', 'ar_SA').format(DateTime.now()).replaceAll('٠','0').replaceAll('١','1').replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5').replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9'),
                                  style: theme.textTheme.titleMedium?.copyWith(color: theme.hintColor, fontFamily: 'Amiri'),
                                ),
                              ],
                            ),
                          ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                                border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                              ),
                              child: Icon(Icons.auto_awesome_mosaic, color: theme.primaryColor, size: 32),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Large Hero Button for Mushaf
                  InkWell(
                    onTap: () => Navigator.push(context, _createLuxuryRoute(const MushafScreen())),
                    borderRadius: BorderRadius.circular(25),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [theme.primaryColor, theme.primaryColor.withValues(alpha: 0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 8))],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('المصحف الشريف', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Amiri')),
                                const SizedBox(height: 8),
                                Text('Tilaawah, Tafseer, Audio', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
                            ),
                            child: const Icon(Icons.menu_book_outlined, color: Colors.white, size: 42),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                // Bookmark Card
                BlocBuilder<QuranCubit, QuranState>(
                  builder: (context, state) {
                    if (state is QuranLoaded) {
                      final int displayPage = state.lastReadPage > 0 ? state.lastReadPage : 1;
                      final double progress = displayPage / 604.0;
                      final int percentage = (progress * 100).toInt();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.bookmark_rounded, color: theme.primaryColor, size: 28),
                                      const SizedBox(width: 12),
                                      Text('متابعة الختمة', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
                                    ],
                                  ),
                                  Text('$percentage%', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFFD4AF37)),
                                  minHeight: 8,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      state.lastReadPage > 0 ? 'توقفت عند الصفحة ${state.lastReadPage}' : 'ابدأ ختمتك الآن', 
                                      style: theme.textTheme.bodyMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.push(context, _createLuxuryRoute(const MushafScreen())),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: theme.primaryColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                    ),
                                    child: const Text('أكمل القراءة', style: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                
                SmartWirdCard(
                  onTap: (targetPage) {
                    Navigator.push(context, _createLuxuryRoute(MushafScreen(initialPage: targetPage)));
                  },
                ),
                
                const DailyAyahCard(),
                
                const SizedBox(height: 30),
                
                const DailyInspirationCard(),
                
                const SizedBox(height: 30),
                
                Text('الخدمات الرئيسية', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                const SizedBox(height: 16),
                
                // Grid for other services
                Row(
                  children: [
                    Expanded(child: _buildLuxuryMenuItem(context, context.translate('adhkar'), Icons.spa_outlined, () => Navigator.push(context, _createLuxuryRoute(const AdhkarScreen())))),
                    const SizedBox(width: 20),
                    Expanded(child: _buildLuxuryMenuItem(context, context.translate('search_placeholder').split(' ')[0], Icons.search_outlined, () => Navigator.push(context, _createLuxuryRoute(const SearchScreen())))),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildLuxuryMenuItem(context, 'الفهرس', Icons.format_list_numbered_rtl_outlined, () => Navigator.push(context, _createLuxuryRoute(const IndexScreen())))),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _buildLuxuryMenuItem(
                        context,
                        context.translate('ibnashir'),
                        Icons.auto_stories_outlined,
                        () => Navigator.push(context, _createLuxuryRoute(const IbnAshirOverviewScreen())),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Quiz row
                Row(
                  children: [
                    Expanded(
                      child: _buildLuxuryMenuItem(context, 'المسابقات', Icons.emoji_events_outlined, () => Navigator.push(context, _createLuxuryRoute(const QuizScreen()))),
                    ),
                    const SizedBox(width: 20),
                    const Spacer(),
                  ],
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Route _createLuxuryRoute(Widget screen) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionDuration: const Duration(milliseconds: 600),
      reverseTransitionDuration: const Duration(milliseconds: 500),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.90;
        const end = 1.0;
        const curve = Curves.easeOutCubic;
        
        final scaleTween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        final fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: curve));

        return FadeTransition(
          opacity: animation.drive(fadeTween),
          child: ScaleTransition(
            scale: animation.drive(scaleTween),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildLuxuryMenuItem(BuildContext context, String title, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: theme.cardColor.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.primaryColor.withValues(alpha: 0.15), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.primaryColor.withValues(alpha: 0.1),
                  border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                ),
                child: InteractiveIcon(icon: icon, color: theme.primaryColor, size: 30),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Amiri',
                  color: theme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
            boxShadow: [BoxShadow(color: theme.primaryColor.withValues(alpha: 0.2), blurRadius: 20)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 50, height: 5, decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10))),
                const SizedBox(height: 20),
                Text('إعدادات المصحف', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                const SizedBox(height: 20),
                _buildSettingsOption(context, 'رواية حفص عن عاصم', 'الرواية الافتراضية المعتمدة في أغلب دول العالم', Icons.menu_book_outlined, () {
                  context.read<QuranCubit>().changeRiwaya('hafs');
                  Navigator.pop(context);
                }),
                const SizedBox(height: 12),
                _buildSettingsOption(context, 'رواية ورش عن نافع', 'برسم المصحف المدني الخاص برواية ورش', Icons.auto_stories_outlined, () {
                  context.read<QuranCubit>().changeRiwaya('warsh');
                  Navigator.pop(context);
                }),
                const SizedBox(height: 12),
                _buildSettingsOption(context, 'الإعدادات المتقدمة', 'التحكم بالخطوط والسمات التكيفية', Icons.tune_outlined, () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                }),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsOption(BuildContext context, String title, String subtitle, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
          color: theme.primaryColor.withValues(alpha: 0.05),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: theme.primaryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: InteractiveIcon(icon: icon, color: theme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: theme.primaryColor),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('اختر المظهر'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeType.values.map((type) {
            return ListTile(
              title: Text(_getThemeName(type)),
              onTap: () {
                context.read<ThemeCubit>().changeTheme(type);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getThemeName(ThemeType type) {
    switch (type) {
      case ThemeType.royalGold: return 'الذهبي الملكي';
      case ThemeType.oledNight: return 'الأسود الحالك';
      case ThemeType.vintageSepia: return 'ورق البردي';
      case ThemeType.neutralGrey: return 'الرمادي المحايد';
      case ThemeType.softNavy: return 'الكحلي الهادئ';
      case ThemeType.royalEmerald: return 'الزمردي الملكي';
    }
  }
}
