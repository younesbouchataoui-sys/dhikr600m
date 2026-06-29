import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/quran_cubit.dart';
import '../../data/models/quran_model.dart';
import '../../core/services/audio_service.dart';
import '../../data/datasources/database_helper.dart';
import '../../core/utils/share_helper.dart' as import_share_helper;
import 'glass_card.dart';

class DailyAyahCard extends StatefulWidget {
  const DailyAyahCard({super.key});

  @override
  State<DailyAyahCard> createState() => _DailyAyahCardState();
}

class _DailyAyahCardState extends State<DailyAyahCard> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isLoading = true;
  final bool _isPlaying = false;
  late AnimationController _celebrateController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadIndex();
    _celebrateController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _celebrateController, curve: Curves.easeInOut)
    );
    _celebrateController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _celebrateController.reverse();
      }
    });
  }

  Future<void> _loadIndex() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentIndex = prefs.getInt('daily_ayah_index') ?? 0;
      if (_currentIndex >= 6236) _currentIndex = 0; // Reset if finished
      _isLoading = false;
    });
  }

  Future<void> _markAsMemorized() async {
    _celebrateController.forward();
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentIndex++;
      if (_currentIndex >= 6236) _currentIndex = 0; // Wrap around
    });
    await prefs.setInt('daily_ayah_index', _currentIndex);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.star, color: Colors.amber),
              SizedBox(width: 10),
              Text('ما شاء الله! تمت إضافة الآية لرصيد حفظك.', style: TextStyle(fontFamily: 'Amiri', fontSize: 16)),
            ],
          ),
          backgroundColor: Colors.teal.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Map<String, dynamic>? _getAyahByIndex(int index, List<Surah> surahs) {
    if (surahs.isEmpty) return null;
    int currentIndex = 0;
    for (var surah in surahs) {
      if (index < currentIndex + surah.ayahs.length) {
        final int ayahIndex = index - currentIndex;
        return {
          'surah': surah,
          'ayah': surah.ayahs[ayahIndex]
        };
      }
      currentIndex += surah.ayahs.length;
    }
    return {'surah': surahs.first, 'ayah': surahs.first.ayahs.first};
  }

  @override
  void dispose() {
    _celebrateController.dispose();
    super.dispose();
  }

  void _showTafseerDialog(BuildContext context, int surahNumber, int ayahNumber) async {
    final tafseerMap = await DatabaseHelper.instance.getTafseerMap(surahNumber, [ayahNumber]);
    final tafseerText = tafseerMap['${surahNumber}_$ayahNumber'] ?? 'التفسير غير متوفر';

    if (!mounted) return;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [
            BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.3), blurRadius: 20, spreadRadius: 2),
          ]
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 50,
              height: 5,
              decoration: BoxDecoration(color: Colors.grey.withOpacity(0.5), borderRadius: BorderRadius.circular(10)),
            ),
            const Text('التفسير الميسر', style: TextStyle(fontFamily: 'Amiri', fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFD4AF37))),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Text(
                  tafseerText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 22, height: 1.8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReciterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('اختر القارئ', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Amiri', color: Color(0xFFD4AF37))),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: AudioService.instance.reciters.length,
              itemBuilder: (context, index) {
                final reciterId = AudioService.instance.reciters.keys.elementAt(index);
                final reciterName = AudioService.instance.reciters.values.elementAt(index);
                final isSelected = AudioService.instance.currentReciter == reciterId;
                
                return ListTile(
                  title: Text(reciterName, style: TextStyle(fontFamily: 'Amiri', fontSize: 18, color: isSelected ? const Color(0xFFD4AF37) : null)),
                  trailing: isSelected ? const Icon(Icons.check, color: Color(0xFFD4AF37)) : null,
                  onTap: () {
                    AudioService.instance.changeReciter(reciterId);
                    setState(() {});
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SizedBox.shrink();

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        if (state is! QuranLoaded) return const SizedBox.shrink();

        final data = _getAyahByIndex(_currentIndex, state.surahs);
        if (data == null) return const SizedBox.shrink();

        final Surah surah = data['surah'];
        final Ayah ayah = data['ayah'];
        final theme = Theme.of(context);

        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: child,
            );
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
            child: GlassCard(
              isOrnate: true,
              padding: const EdgeInsets.all(0),
              color: theme.primaryColor.withOpacity(0.05),
              child: Column(
                children: [
                  // Luxury Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [theme.primaryColor.withOpacity(0.9), theme.primaryColor.withOpacity(0.6)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.star_purple500_sharp, color: Colors.amber, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'آية كل يوم',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Amiri',
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'سورة ${surah.name} - الآية ${ayah.numberInSurah}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Ayah Text
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        Text(
                          ayah.text.replaceAll('\u06DD', ''),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 26,
                            height: 1.8,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(Icons.brightness_5_outlined, size: 40, color: const Color(0xFFD4AF37).withOpacity(0.6)),
                            Text(
                              '${ayah.numberInSurah}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFFD4AF37), fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.share, color: Color(0xFFD4AF37), size: 28),
                              onPressed: () {
                                import_share_helper.ShareHelper.shareAyah(
                                  text: ayah.text.replaceAll('\u06DD', ''),
                                  surahName: surah.name,
                                  ayahNumber: ayah.numberInSurah,
                                );
                              },
                              tooltip: 'مشاركة بطاقة',
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.menu_book, color: Color(0xFFD4AF37), size: 28),
                              onPressed: () => _showTafseerDialog(context, surah.number, ayah.numberInSurah),
                              tooltip: 'التفسير',
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: Icon(AudioService.instance.loopMode ? Icons.repeat_one : Icons.repeat, color: const Color(0xFFD4AF37), size: 28),
                              onPressed: () {
                                setState(() {
                                  AudioService.instance.toggleLoopMode();
                                });
                              },
                              tooltip: 'تكرار',
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              icon: const Icon(Icons.person_search, color: Color(0xFFD4AF37), size: 28),
                              onPressed: () => _showReciterDialog(context),
                              tooltip: 'تغيير القارئ',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Play Button
                        Container(
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: StreamBuilder<PlayingAyah?>(
                            stream: AudioService.instance.currentAyahStream,
                            builder: (context, snapshot) {
                              final isThisAyahPlaying = snapshot.data?.surah == surah.number && snapshot.data?.ayah == ayah.numberInSurah;
                              
                              return IconButton(
                                icon: Icon(
                                  isThisAyahPlaying ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded,
                                  color: theme.primaryColor,
                                  size: 32,
                                ),
                                onPressed: () {
                                  if (isThisAyahPlaying) {
                                    AudioService.instance.stop();
                                  } else {
                                    AudioService.instance.playSequence([PlayingAyah(surah.number, ayah.numberInSurah)]);
                                  }
                                },
                              );
                            }
                          ),
                        ),

                        // Progress Indicator
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${(((_currentIndex) / 6236) * 100).toStringAsFixed(1)}%',
                              style: TextStyle(fontSize: 12, color: theme.hintColor, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 80,
                              child: LinearProgressIndicator(
                                value: _currentIndex / 6236,
                                backgroundColor: theme.primaryColor.withOpacity(0.1),
                                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ],
                        ),

                        // Memorized Button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: const Color(0xFFD4AF37).withOpacity(0.5),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: const Icon(Icons.check_circle_outline, size: 20),
                          label: const Text('تم الحفظ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          onPressed: _markAsMemorized,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
