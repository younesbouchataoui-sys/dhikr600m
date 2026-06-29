import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/quran_cubit.dart';
import '../../core/utils/search_normalizer.dart';
import '../../data/datasources/database_helper.dart';
import '../../core/utils/share_helper.dart' as import_share_helper;
import 'mushaf_screen.dart';
import '../widgets/glass_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _quranResults = [];
  List<Map<String, dynamic>> _tafseerResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query, QuranState state) async {
    if (query.isEmpty) {
      setState(() {
        _quranResults = [];
        _tafseerResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final quranRes = <Map<String, dynamic>>[];
    if (state is QuranLoaded) {
      for (var surah in state.surahs) {
        for (var ayah in surah.ayahs) {
          if (SearchNormalizer.matches(query, ayah.text)) {
            quranRes.add({
              'surahName': surah.name,
              'ayahNumber': ayah.numberInSurah,
              'text': ayah.text,
              'page': ayah.page,
            });
          }
        }
      }
    }

    final tafseerRes = <Map<String, dynamic>>[];
    final allTafseer = await DatabaseHelper.instance.getAllTafseer();
    if (state is QuranLoaded) {
      for (var row in allTafseer) {
        final text = row['text'] as String;
        if (SearchNormalizer.matches(query, text)) {
          final surahId = row['surah_id'] as int;
          final ayahId = row['ayah_id'] as int;
          int page = 1;
          String surahName = 'سورة';
          try {
            final surah = state.surahs.firstWhere((s) => s.number == surahId);
            surahName = surah.name;
            final ayah = surah.ayahs.firstWhere((a) => a.numberInSurah == ayahId);
            page = ayah.page;
          } catch (_) {}

          tafseerRes.add({
            'surahName': surahName,
            'ayahNumber': ayahId,
            'text': text,
            'page': page,
          });
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _quranResults = quranRes;
      _tafseerResults = tafseerRes;
      _isSearching = false;
    });
  }

  Widget _buildHighlightedText(String text, String query, TextStyle? baseStyle, Color highlightColor) {
    if (query.isEmpty) return Text(text, style: baseStyle);

    final normalizedQueryWords = SearchNormalizer.normalize(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (normalizedQueryWords.isEmpty) return Text(text, style: baseStyle);

    final List<RegExp> regexes = normalizedQueryWords.map((w) => SearchNormalizer.buildRegex(w)).toList();
    final combinedPattern = regexes.map((r) => r.pattern).join('|');
    final combinedRegex = RegExp(combinedPattern);

    final matches = combinedRegex.allMatches(text).toList();
    if (matches.isEmpty) return Text(text, style: baseStyle);

    final List<TextSpan> spans = [];
    int currentIndex = 0;

    for (var match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(text: text.substring(currentIndex, match.start), style: baseStyle));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: baseStyle?.copyWith(backgroundColor: highlightColor.withValues(alpha: 0.3), color: highlightColor),
      ));
      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(text: text.substring(currentIndex), style: baseStyle));
    }

    return RichText(text: TextSpan(children: spans));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('البحث الذكي المتقدم'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'القرآن الكريم'),
              Tab(text: 'التفسير الميسر'),
            ],
            indicatorColor: Color(0xFFD4AF37),
            labelStyle: TextStyle(fontFamily: 'Amiri', fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.scaffoldBackgroundColor,
                Color.lerp(theme.scaffoldBackgroundColor, theme.primaryColor, 0.05)!,
              ],
            ),
          ),
          child: BlocBuilder<QuranCubit, QuranState>(
            builder: (context, state) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: GlassCard(
                      isOrnate: false,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => _performSearch(val, state),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'ابحث في القرآن والتفسير...',
                          prefixIcon: Icon(Icons.search, color: theme.primaryColor),
                          suffixIcon: _isSearching ? const Padding(
                            padding: EdgeInsets.all(12.0),
                            child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                          ) : null,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildResultsList(theme, _quranResults, 'لا توجد نتائج في القرآن الكريم'),
                        _buildResultsList(theme, _tafseerResults, 'لا توجد نتائج في التفسير الميسر'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList(ThemeData theme, List<Map<String, dynamic>> results, String emptyMessage) {
    if (_searchController.text.isNotEmpty && results.isEmpty && !_isSearching) {
      return Center(child: Text(emptyMessage, style: const TextStyle(fontFamily: 'Amiri', fontSize: 18)));
    }
    
    return ListView.builder(
      itemCount: results.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final result = results[index];
        return TweenAnimationBuilder<double>(
          duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 500).toInt()),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(
                opacity: value,
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: InkWell(
              onTap: () {
                context.read<QuranCubit>().saveLastReadPage(result['page']);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MushafScreen()));
              },
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'سورة ${result["surahName"]}',
                          style: theme.textTheme.titleMedium?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'آية ${result["ayahNumber"]}',
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.primaryColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildHighlightedText(
                      result['text'], 
                      _searchController.text,
                      theme.textTheme.headlineSmall?.copyWith(fontFamily: 'Amiri', height: 1.8),
                      Colors.amber.shade700,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(Icons.share, color: Color(0xFFD4AF37)),
                        onPressed: () {
                          import_share_helper.ShareHelper.shareAyah(
                            text: result['text'].replaceAll('\u06DD', ''),
                            surahName: result['surahName'],
                            ayahNumber: result['ayahNumber'],
                          );
                        },
                        tooltip: 'مشاركة',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
