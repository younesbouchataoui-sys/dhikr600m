import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:extended_image/extended_image.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/utils/quran_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/quran_cubit.dart';
import '../widgets/glass_card.dart';
import '../../data/datasources/database_helper.dart';
import '../../core/services/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'index_screen.dart';
import '../../core/services/ambient_sound_service.dart';

class MushafScreen extends StatefulWidget {
  final int? initialPage;
  const MushafScreen({super.key, this.initialPage});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late PageController _pageController;
  bool _showOverlay = true;
  double _sliderValue = 1.0;
  bool _isSliding = false;
  int _readingMode = 0; // 0: Default, 1: Sepia, 2: Grey, 3: OLED

  @override
  void initState() {
    super.initState();
    _loadReadingMode();
    WakelockPlus.enable();
    final quranState = context.read<QuranCubit>().state;
    int startPage = widget.initialPage ?? 1;
    if (widget.initialPage == null && quranState is QuranLoaded) {
      startPage = quranState.lastReadPage;
    }
    _pageController = PageController(initialPage: startPage - 1);
    _sliderValue = startPage.toDouble();
  }

  Future<void> _loadReadingMode() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _readingMode = prefs.getInt('reading_mode') ?? 0;
      });
    }
  }

  Future<void> _setReadingMode(int mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reading_mode', mode);
    setState(() {
      _readingMode = mode;
    });
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _pageController.dispose();
    AudioService.instance.stop();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final pageNumber = index + 1;
    
    // Play luxury page flip sound
    AmbientSoundService.instance.playPageFlipSound();

    if (!_isSliding) {
      setState(() {
        _sliderValue = pageNumber.toDouble();
        _showOverlay = false; // Hide overlay when reading naturally
      });
    }
    
    final quranCubit = context.read<QuranCubit>();
    quranCubit.saveLastReadPage(pageNumber);

    // Pre-cache next and previous pages (Pre-fetching) for zero latency
    final state = quranCubit.state;
    if (state is QuranLoaded) {
      final riwaya = state.riwaya;
      if (pageNumber < 604) {
        precacheImage(AssetImage(QuranHelpers.getPagePath(pageNumber + 1, riwaya: riwaya)), context);
      }
      if (pageNumber > 1) {
        precacheImage(AssetImage(QuranHelpers.getPagePath(pageNumber - 1, riwaya: riwaya)), context);
      }
    }
  }

  void _showTafseerDialog(BuildContext context, int page, QuranState state) async {
    if (state is! QuranLoaded) return;

    final List<Map<String, dynamic>> pageTafseer = [];
    
    // Find all Ayahs on the current page in the active riwaya (Hafs or Warsh)
    for (var surah in state.surahs) {
      final ayahsInPage = surah.ayahs.where((a) => a.page == page).toList();
      if (ayahsInPage.isNotEmpty) {
        final List<int> ayahNumbers = ayahsInPage.map((a) => a.numberInSurah).toList();
        
        // Fetch Tafseer map from SQLite database
        final tafseerMap = await DatabaseHelper.instance.getTafseerMap(surah.number, ayahNumbers);
        
        final List<TafseerAyah> matchedTafseers = [];
        for (var quranAyah in ayahsInPage) {
          final text = tafseerMap['${surah.number}_${quranAyah.numberInSurah}'] ?? 'التفسير غير متوفر للآية ${quranAyah.numberInSurah}';
          matchedTafseers.add(TafseerAyah(
            numberInSurah: quranAyah.numberInSurah,
            text: text,
          ));
        }

        pageTafseer.add({
          'surah': surah.name,
          'ayahs': matchedTafseers,
        });
      }
    }

    if (!context.mounted) return;
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: theme.primaryColor.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(color: theme.primaryColor.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
            ],
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 20),
                height: 5,
                width: 60,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Text('التفسير الميسر', style: theme.textTheme.displayMedium),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: pageTafseer.length,
                  itemBuilder: (context, index) {
                    final section = pageTafseer[index];
                    final String surahName = section['surah'];
                    final List ayahs = section['ayahs'];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: theme.primaryColor),
                            ),
                            child: Text('سورة $surahName', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                          ),
                        ),
                        ...ayahs.map((ayah) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 24.0),
                            child: GlassCard(
                              padding: const EdgeInsets.all(16),
                              color: theme.cardColor.withOpacity(0.5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: theme.primaryColor,
                                        radius: 16,
                                        child: Text('${ayah.numberInSurah}', style: const TextStyle(color: Colors.white, fontSize: 14)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'الآية ${ayah.numberInSurah}',
                                          style: theme.textTheme.bodyLarge?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    ayah.text, // This is the tafseer text from ar.muyassar
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontFamily: theme.textTheme.headlineMedium?.fontFamily,
                                      fontSize: 20,
                                      height: 1.8,
                                    ),
                                    textAlign: TextAlign.justify,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    Color bgColor = isDark ? Colors.black : Colors.white;
    if (_readingMode == 1) {
      bgColor = const Color(0xFFFDFBF7); // Creamy/Sepia background
    } else if (_readingMode == 2) bgColor = const Color(0xFFE0E0E0); // Grey background
    else if (_readingMode == 3) bgColor = Colors.black; // OLED Black

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        String riwaya = 'hafs';
        if (state is QuranLoaded) {
          riwaya = state.riwaya;
        }

        return Scaffold(
          backgroundColor: bgColor,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth > 600;
              return OrientationBuilder(
                builder: (context, orientation) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _showOverlay = !_showOverlay;
                      });
                    },
                    child: Stack(
                      children: [
                        // The Mushaf Pages
                        PageView.builder(
                          controller: _pageController,
                          reverse: false, // Left to Right scroll
                          itemCount: 604,
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, index) {
                            final pageNumber = index + 1;
                            final assetPath = QuranHelpers.getPagePath(pageNumber, riwaya: riwaya);
                            final imageUrl = QuranHelpers.getPageUrl(pageNumber, riwaya: riwaya);
                            final colorFilter = QuranHelpers.getReadingModeFilter(_readingMode, theme.brightness);
                            
                            Widget buildImage(String path, bool isAsset) {
                              return ExtendedImage(
                                image: isAsset ? AssetImage(path) as ImageProvider : NetworkImage(path),
                                fit: isTablet ? BoxFit.contain : (orientation == Orientation.portrait ? BoxFit.fill : BoxFit.fitWidth),
                                mode: (isTablet || orientation == Orientation.portrait) ? ExtendedImageMode.gesture : ExtendedImageMode.none,
                            initGestureConfigHandler: orientation == Orientation.portrait ? (state) {
                              return GestureConfig(
                                minScale: 1.0,
                                animationMinScale: 0.7,
                                maxScale: 3.0,
                                animationMaxScale: 3.5,
                                speed: 1.0,
                                inertialSpeed: 100.0,
                                initialScale: 1.0,
                                inPageView: true,
                              );
                            } : null,
                            loadStateChanged: (ExtendedImageState state) {
                              switch (state.extendedImageLoadState) {
                                case LoadState.loading:
                                  return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                                case LoadState.completed:
                                  return null;
                                case LoadState.failed:
                                  if (isAsset) {
                                    return buildImage(imageUrl, false);
                                  }
                                  return Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.wifi_off, size: 50, color: Colors.grey),
                                        const SizedBox(height: 10),
                                        Text('تأكد من الاتصال بالإنترنت\nالصفحة $pageNumber', textAlign: TextAlign.center),
                                        const SizedBox(height: 10),
                                        ElevatedButton(
                                          onPressed: () => state.reLoadImage(),
                                          child: const Text('إعادة المحاولة'),
                                        ),
                                      ],
                                    ),
                                  );
                              }
                            },
                          );
                        }

                        Widget imageWidget = buildImage(assetPath, true);

                        if (colorFilter != null) {
                          imageWidget = ColorFiltered(colorFilter: colorFilter, child: imageWidget);
                        }

                        if (riwaya == 'hafs') {
                          imageWidget = Container(
                            margin: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 24.0),
                            child: CustomPaint(
                              painter: _MushafBorderPainter(color: const Color(0xFFD4AF37)), // Gold color
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: imageWidget,
                              ),
                            ),
                          );
                        }

                        Widget finalWidget;
                        if (orientation == Orientation.landscape) {
                          finalWidget = SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: imageWidget,
                          );
                        } else {
                          finalWidget = imageWidget;
                        }

                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            double value = 1.0;
                            if (_pageController.position.haveDimensions) {
                              value = _pageController.page! - index;
                            } else {
                              // Initial render fallback
                              value = (_pageController.initialPage - index).toDouble();
                            }
                            value = value.clamp(-1.0, 1.0);

                            // Calculate 3D rotation for RTL reading (reverse: true)
                            final double rotationY = value * -3.14159 / 2;
                            final Matrix4 transform = Matrix4.identity()
                              ..setEntry(3, 2, 0.001) // perspective
                              ..rotateY(rotationY);

                            return Transform(
                              transform: transform,
                              alignment: value > 0 ? Alignment.centerLeft : Alignment.centerRight,
                              child: child,
                            );
                          },
                          child: finalWidget,
                        );
                      },
                ),

                // Ornate Top Header
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  top: _showOverlay ? 0 : -100,
                  left: 0,
                  right: 0,
                  child: _buildOrnateHeader(context),
                ),

                // Ornate Bottom Footer
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  bottom: _showOverlay ? 0 : -160,
                  left: 0,
                  right: 0,
                  child: _buildOrnateFooter(context),
                ),
              ],
            ),
          );
        },
      );
    },
  ),
);
      },
    );
  }

  Widget _buildOrnateHeader(BuildContext context) {
    final theme = Theme.of(context);
    final quranState = context.read<QuranCubit>().state;
    int page = 1;
    String surahName = 'الفاتحة';
    
    if (_isSliding) {
      page = _sliderValue.round();
    } else if (_pageController.hasClients) {
      page = (_pageController.page?.round() ?? 0) + 1;
    } else if (quranState is QuranLoaded) {
      page = quranState.lastReadPage;
    }
    
    if (quranState is QuranLoaded) {
      surahName = QuranHelpers.getSurahNameFromPage(page, quranState.surahs);
      if (surahName.isEmpty) surahName = 'الفاتحة';
    }
    final cleanSurahName = surahName.replaceAll('سورة', '').trim();

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, bottom: 8, left: 16, right: 16),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor.withValues(alpha: 0.7),
            border: Border(bottom: BorderSide(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, color: theme.primaryColor, size: 22),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.bookmark_border_rounded, color: theme.primaryColor, size: 24),
                    tooltip: 'حفظ الصفحة',
                    onPressed: () {
                      context.read<QuranCubit>().saveLastReadPage(page);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم حفظ الصفحة $page بنجاح', style: const TextStyle(fontFamily: 'Amiri')),
                          backgroundColor: const Color(0xFFD4AF37),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  StreamBuilder<bool>(
                    stream: AmbientSoundService.instance.playingStream,
                    builder: (context, snapshot) {
                      final isPlaying = snapshot.data ?? AmbientSoundService.instance.isPlaying;
                      return IconButton(
                        icon: Icon(isPlaying ? Icons.cloud : Icons.cloud_outlined, color: theme.primaryColor, size: 24),
                        tooltip: 'صوت المطر المحيطي',
                        onPressed: () => AmbientSoundService.instance.togglePlay(),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.display_settings_rounded, color: theme.primaryColor, size: 24),
                    tooltip: 'أوضاع القراءة',
                    onPressed: () => _showReadingModeDialog(context, theme),
                  ),
                  IconButton(
                    icon: Icon(Icons.repeat_rounded, color: theme.primaryColor, size: 24),
                    tooltip: 'تحفيظ الآيات',
                    onPressed: () {
                      _showMemorizationDialog(context, page, quranState);
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.menu_book_rounded, color: theme.primaryColor, size: 24),
                    tooltip: 'تفسير الصفحة',
                    onPressed: () {
                      _showTafseerDialog(context, page, quranState);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReadingModeDialog(BuildContext context, ThemeData theme) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.5), width: 1.5),
            boxShadow: [
              BoxShadow(color: theme.primaryColor.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: 5),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(color: const Color(0xFFD4AF37).withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 20),
              Text('أوضاع القراءة الفاخرة', style: theme.textTheme.headlineSmall?.copyWith(fontFamily: 'Amiri', fontWeight: FontWeight.bold, color: theme.primaryColor)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  _buildModeOption(ctx, theme, 'الافتراضي', 0, Icons.brightness_auto, theme.cardColor),
                  _buildModeOption(ctx, theme, 'ورق كريمي', 1, Icons.menu_book, const Color(0xFFF4ECD8)),
                  _buildModeOption(ctx, theme, 'تعتيم', 2, Icons.brightness_4, const Color(0xFFD3D3D3)),
                  _buildModeOption(ctx, theme, 'ليلي عميق', 3, Icons.nightlight_round, Colors.black, isDarkMode: true),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      }
    );
  }

  Widget _buildModeOption(BuildContext context, ThemeData theme, String title, int mode, IconData icon, Color color, {bool isDarkMode = false}) {
    final isSelected = _readingMode == mode;
    return InkWell(
      onTap: () {
        _setReadingMode(mode);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent, width: 2),
          boxShadow: isSelected ? [BoxShadow(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), blurRadius: 8)] : [],
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: isDarkMode ? Colors.white : (mode == 0 ? theme.iconTheme.color : Colors.black87)),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : (mode == 0 ? theme.textTheme.bodyMedium?.color : Colors.black87),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showPageSearchDialog(BuildContext context, ThemeData theme) {
    final TextEditingController pageController = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.5), width: 1.5),
              boxShadow: [
                BoxShadow(color: theme.primaryColor.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: 5),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(color: const Color(0xFFD4AF37).withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10)),
                ),
                const SizedBox(height: 20),
                const Icon(Icons.search_rounded, size: 48, color: Color(0xFFD4AF37)),
                const SizedBox(height: 12),
                Text('البحث عن صفحة', style: theme.textTheme.headlineSmall?.copyWith(fontFamily: 'Amiri', fontWeight: FontWeight.bold, color: theme.primaryColor)),
                const SizedBox(height: 8),
                Text('أدخل رقم الصفحة من 1 إلى 604', style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                const SizedBox(height: 24),
                TextField(
                  controller: pageController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Amiri'),
                  decoration: InputDecoration(
                    hintText: 'رقم الصفحة',
                    filled: true,
                    fillColor: theme.cardColor,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: const Color(0xFFD4AF37).withValues(alpha: 0.3))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onSubmitted: (val) => _submitPageSearch(val, ctx),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    onPressed: () => _submitPageSearch(pageController.text, ctx),
                    child: const Text('انتقال', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Amiri')),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }
    );
  }

  void _submitPageSearch(String val, BuildContext ctx) {
    final int? p = int.tryParse(val);
    if (p != null && p >= 1 && p <= 604) {
      Navigator.pop(ctx);
      if (_pageController.hasClients) {
        _pageController.jumpToPage(p - 1);
      }
    } else {
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('الرجاء إدخال رقم صحيح بين 1 و 604', textAlign: TextAlign.center)));
    }
  }

  void _showMemorizationDialog(BuildContext context, int page, QuranState quranState) {
    if (quranState is! QuranLoaded) return;
    
    final theme = Theme.of(context);
    final List<PlayingAyah> pageAyahs = [];
    
    for (var surah in quranState.surahs) {
      final ayahsInPage = surah.ayahs.where((a) => a.page == page).toList();
      for (var a in ayahsInPage) {
        pageAyahs.add(PlayingAyah(surah.number, a.numberInSurah));
      }
    }
    
    if (pageAyahs.isEmpty) return;

    int startAyahIndex = 0;
    int endAyahIndex = pageAyahs.length - 1;
    int repeatCount = 3; // Default 3 times
    final repeatOptions = [1, 3, 5, 10, -1]; // -1 for infinite

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('تحفيظ الآيات صفحة $page', style: theme.textTheme.titleLarge?.copyWith(fontFamily: 'Amiri', color: theme.primaryColor, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text('من آية', style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                            ),
                            child: DropdownButton<int>(
                              value: startAyahIndex,
                              underline: const SizedBox(),
                              items: List.generate(pageAyahs.length, (index) {
                                final a = pageAyahs[index];
                                return DropdownMenuItem(
                                  value: index,
                                  child: Text('${a.surah}:${a.ayah}', style: const TextStyle(fontFamily: 'Amiri')),
                                );
                              }),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() {
                                    startAyahIndex = val;
                                    if (endAyahIndex < startAyahIndex) endAyahIndex = startAyahIndex;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text('إلى آية', style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: theme.primaryColor.withValues(alpha: 0.2)),
                            ),
                            child: DropdownButton<int>(
                              value: endAyahIndex,
                              underline: const SizedBox(),
                              items: List.generate(pageAyahs.length, (index) {
                                final a = pageAyahs[index];
                                return DropdownMenuItem(
                                  value: index,
                                  child: Text('${a.surah}:${a.ayah}', style: const TextStyle(fontFamily: 'Amiri')),
                                );
                              }),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() {
                                    endAyahIndex = val;
                                    if (startAyahIndex > endAyahIndex) startAyahIndex = endAyahIndex;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('التكرار', style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: repeatOptions.map((opt) {
                      final isSelected = repeatCount == opt;
                      final label = opt == -1 ? 'مستمر' : '$opt مرات';
                      return ChoiceChip(
                        label: Text(label),
                        selected: isSelected,
                        selectedColor: theme.primaryColor,
                        labelStyle: TextStyle(color: isSelected ? Colors.white : theme.primaryColor),
                        onSelected: (selected) {
                          if (selected) {
                            setModalState(() => repeatCount = opt);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.white),
                      label: const Text('بدء التحفيظ', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.pop(context);
                        final selectedRange = pageAyahs.sublist(startAyahIndex, endAyahIndex + 1);
                        
                        if (repeatCount == -1) {
                          // Infinite Loop
                          AudioService.instance.setLoopMode(true);
                          AudioService.instance.playSequence(selectedRange);
                        } else {
                          // Fixed Loop
                          AudioService.instance.setLoopMode(false);
                          final List<PlayingAyah> playlist = [];
                          for (int i = 0; i < repeatCount; i++) {
                            playlist.addAll(selectedRange);
                          }
                          AudioService.instance.playSequence(playlist);
                        }
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('بدء تكرار \${selectedRange.length} آيات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Amiri')),
                            backgroundColor: theme.primaryColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOrnateFooter(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: BlocBuilder<QuranCubit, QuranState>(
        builder: (context, state) {
          int page = 1;
          String juzName = 'الجزء الأول';
          String surahName = 'الفاتحة';

          if (_isSliding) {
            page = _sliderValue.round();
          } else if (_pageController.hasClients) {
            page = (_pageController.page?.round() ?? 0) + 1;
          } else if (state is QuranLoaded) {
            page = state.lastReadPage;
          }

          final List<PlayingAyah> pageAyahs = [];
          if (state is QuranLoaded) {
            juzName = QuranHelpers.getJuzNameFromPage(page, state.surahs);
            surahName = QuranHelpers.getSurahNameFromPage(page, state.surahs);
            if (juzName.isEmpty) juzName = 'الجزء الأول';
            if (surahName.isEmpty) surahName = 'الفاتحة';
            
            for (var surah in state.surahs) {
              final ayahsInPage = surah.ayahs.where((a) => a.page == page).toList();
              for (var a in ayahsInPage) {
                pageAyahs.add(PlayingAyah(surah.number, a.numberInSurah));
              }
            }
          }

          final cleanSurahName = surahName.replaceAll('سورة', '').trim();

          return Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 1),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 15, offset: const Offset(0, -3)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row 1: Smart Slider
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: theme.primaryColor,
                          inactiveTrackColor: theme.primaryColor.withValues(alpha: 0.2),
                          thumbColor: const Color(0xFFD4AF37),
                          overlayColor: const Color(0xFFD4AF37).withValues(alpha: 0.2),
                          trackHeight: 4.0,
                          valueIndicatorTextStyle: const TextStyle(fontFamily: 'Amiri', fontSize: 16),
                        ),
                        child: Slider(
                          value: _sliderValue,
                          min: 1,
                          max: 604,
                          divisions: 603,
                          label: 'سورة $cleanSurahName - ص $page',
                          onChangeStart: (_) {
                            setState(() => _isSliding = true);
                          },
                          onChanged: (val) {
                            setState(() {
                              _sliderValue = val;
                            });
                          },
                          onChangeEnd: (val) {
                            setState(() {
                              _isSliding = false;
                            });
                            if (_pageController.hasClients) {
                              _pageController.jumpToPage(val.toInt() - 1);
                            }
                          },
                        ),
                      ),
                      
                      // Row 2: Single line page details (Juz, Surah, Page)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(4),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const IndexScreen(initialTabIndex: 1)));
                            },
                            child: Text(
                              juzName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor.withValues(alpha: 0.8),
                                fontFamily: 'Amiri',
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('•', style: TextStyle(color: const Color(0xFFD4AF37).withValues(alpha: 0.8), fontSize: 14)),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(4),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const IndexScreen()));
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Text(
                                cleanSurahName,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                  fontFamily: 'Amiri',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('•', style: TextStyle(color: const Color(0xFFD4AF37).withValues(alpha: 0.8), fontSize: 14)),
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(4),
                            onTap: () {
                              _showPageSearchDialog(context, theme);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Text(
                                'صفحة ${QuranHelpers.formatAyahNumber(page).replaceAll('\u06DD', '')}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor.withValues(alpha: 0.8),
                                  fontFamily: 'Amiri',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16, color: Color(0xFFD4AF37), thickness: 0.3),
                      // Row 3: Audio Control Bar (Speed, Loop, Play)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Speed Control
                          InkWell(
                            onTap: () {
                              final currentSpeed = AudioService.instance.playbackSpeed;
                              double newSpeed = 1.0;
                              if (currentSpeed == 1.0) {
                                newSpeed = 1.25;
                              } else if (currentSpeed == 1.25) newSpeed = 1.5;
                              else if (currentSpeed == 1.5) newSpeed = 0.75;
                              AudioService.instance.setPlaybackSpeed(newSpeed);
                              setState(() {}); // refresh UI for speed
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: theme.primaryColor.withValues(alpha: 0.1),
                              ),
                              child: Text(
                                '${AudioService.instance.playbackSpeed}x',
                                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor),
                              ),
                            ),
                          ),
                          
                          // Reciter & Controls
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StreamBuilder<PlayerState>(
                                stream: AudioService.instance.player.playerStateStream,
                                builder: (context, snapshot) {
                                  final playerState = snapshot.data;
                                  final processingState = playerState?.processingState;
                                  final playing = playerState?.playing ?? false;
                                  
                                  if (processingState == ProcessingState.loading || processingState == ProcessingState.buffering) {
                                    return const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2));
                                  }
                                  
                                  if (playing) {
                                    return IconButton(
                                      icon: Icon(Icons.pause_circle_filled_rounded, color: theme.primaryColor, size: 36),
                                      onPressed: () => AudioService.instance.pause(),
                                      padding: EdgeInsets.zero,
                                    );
                                  } else {
                                    return IconButton(
                                      icon: Icon(Icons.play_circle_fill_rounded, color: theme.primaryColor, size: 36),
                                      onPressed: () {
                                        if (processingState == ProcessingState.idle || processingState == ProcessingState.completed) {
                                          AudioService.instance.playSequence(pageAyahs);
                                        } else {
                                          AudioService.instance.resume();
                                        }
                                      },
                                      padding: EdgeInsets.zero,
                                    );
                                  }
                                },
                              ),
                              const SizedBox(width: 4),
                              StreamBuilder<PlayerState>(
                                stream: AudioService.instance.player.playerStateStream,
                                builder: (context, snapshot) {
                                  final processingState = snapshot.data?.processingState;
                                  if (processingState != null && processingState != ProcessingState.idle) {
                                    return IconButton(
                                      icon: Icon(Icons.stop_circle_rounded, color: theme.primaryColor.withValues(alpha: 0.7), size: 28),
                                      onPressed: () => AudioService.instance.stop(),
                                      padding: EdgeInsets.zero,
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                          
                          // Loop Mode Control
                          IconButton(
                            icon: Icon(
                              AudioService.instance.loopMode ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                              color: AudioService.instance.loopMode ? const Color(0xFFD4AF37) : theme.primaryColor.withValues(alpha: 0.5),
                            ),
                            onPressed: () {
                              AudioService.instance.toggleLoopMode();
                              setState(() {}); // refresh UI for loop
                            },
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MushafBorderPainter extends CustomPainter {
  final Color color;

  _MushafBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Outer thick frame
    final Paint thickPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
      
    // Inner thin frames
    final Paint thinPaint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Background fill for the margin
    final Paint marginFill = Paint()
      ..color = color.withValues(alpha: 0.03)
      ..style = PaintingStyle.fill;

    // Draw Margin Fill
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), marginFill);
    
    // Draw 3 layers of rectangles for an ornate look
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), thickPaint);
    canvas.drawRect(Rect.fromLTWH(4, 4, w - 8, h - 8), thinPaint);
    canvas.drawRect(Rect.fromLTWH(12, 12, w - 24, h - 24), thickPaint);
    canvas.drawRect(Rect.fromLTWH(15, 15, w - 30, h - 30), thinPaint);

    final double cornerSize = 40.0;

    // Draw Ornate Corners
    _drawOrnateCorner(canvas, const Offset(0, 0), cornerSize, 0); // Top Left
    _drawOrnateCorner(canvas, Offset(w, 0), cornerSize, 1); // Top Right
    _drawOrnateCorner(canvas, Offset(w, h), cornerSize, 2); // Bottom Right
    _drawOrnateCorner(canvas, Offset(0, h), cornerSize, 3); // Bottom Left
    
    // Draw side ornaments
    _drawSideOrnament(canvas, Offset(w / 2, 0), true); // Top
    _drawSideOrnament(canvas, Offset(w / 2, h), true); // Bottom
    _drawSideOrnament(canvas, Offset(0, h / 2), false); // Left
    _drawSideOrnament(canvas, Offset(w, h / 2), false); // Right
  }

  void _drawOrnateCorner(Canvas canvas, Offset center, double size, int rotationQuad) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationQuad * 3.14159 / 2);
    
    final path = Path();
    path.moveTo(0, size);
    path.cubicTo(size * 0.3, size, size * 0.7, size * 0.7, size, 0);
    path.lineTo(0, 0);
    path.close();
    
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
      
    canvas.drawPath(path, fillPaint);
    
    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    canvas.drawPath(path, linePaint);
    
    // Inner decorative curve
    final innerPath = Path();
    innerPath.moveTo(0, size * 0.7);
    innerPath.quadraticBezierTo(size * 0.3, size * 0.3, size * 0.7, 0);
    canvas.drawPath(innerPath, linePaint..strokeWidth = 1.0);
    
    // Corner dot
    canvas.drawCircle(Offset(size * 0.2, size * 0.2), 3, fillPaint..color = color);

    canvas.restore();
  }
  
  void _drawSideOrnament(Canvas canvas, Offset center, bool isHorizontal) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
      
    final path = Path();
    if (isHorizontal) {
      path.moveTo(-15, 0);
      path.quadraticBezierTo(0, 10, 15, 0);
      path.quadraticBezierTo(0, -10, -15, 0);
    } else {
      path.moveTo(0, -15);
      path.quadraticBezierTo(10, 0, 0, 15);
      path.quadraticBezierTo(-10, 0, 0, -15);
    }
    canvas.drawPath(path, paint);
    
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class TafseerAyah {
  final int numberInSurah;
  final String text;
  TafseerAyah({required this.numberInSurah, required this.text});
}
