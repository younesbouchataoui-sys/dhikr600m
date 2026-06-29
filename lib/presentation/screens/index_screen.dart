import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/quran_cubit.dart';
import '../../core/utils/quran_helpers.dart';
import 'mushaf_screen.dart';
import '../widgets/glass_card.dart';

class IndexScreen extends StatelessWidget {
  final int initialTabIndex;
  const IndexScreen({super.key, this.initialTabIndex = 0});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: initialTabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الفهرس'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'السور'),
              Tab(text: 'الأجزاء'),
            ],
          ),
        ),
        body: BlocBuilder<QuranCubit, QuranState>(
          builder: (context, state) {
            if (state is QuranLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is QuranLoaded) {
              return TabBarView(
                children: [
                  _buildSurahList(context, state.surahs, theme),
                  _buildJuzList(context, state.surahs, theme),
                ],
              );
            }
            return const Center(child: Text('جاري التحميل...'));
          },
        ),
      ),
    );
  }

  Widget _buildSurahList(BuildContext context, List<dynamic> surahs, ThemeData theme) {
    return ListView.builder(
      itemCount: surahs.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final surah = surahs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: InkWell(
            onTap: () {
              // Set the page to the surah's first page
              context.read<QuranCubit>().saveLastReadPage(surah.ayahs.first.page);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MushafScreen()));
            },
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: theme.primaryColor, width: 2),
                    ),
                    child: Text('${surah.number}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('سورة ${surah.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text('${surah.ayahs.length} آية • ${surah.revelationType == 'Meccan' ? 'مكية' : 'مدنية'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  Text('صفحة ${surah.ayahs.first.page}', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildJuzList(BuildContext context, List<dynamic> surahs, ThemeData theme) {
    // Generate Juz list mapping
    final Map<int, int> juzStartPages = {};
    for (var surah in surahs) {
      for (var ayah in surah.ayahs) {
        if (!juzStartPages.containsKey(ayah.juz)) {
          juzStartPages[ayah.juz] = ayah.page;
        }
      }
    }

    return ListView.builder(
      itemCount: 30,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final juz = index + 1;
        final startPage = juzStartPages[juz] ?? 1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: InkWell(
            onTap: () {
              context.read<QuranCubit>().saveLastReadPage(startPage);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MushafScreen()));
            },
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bookmark_border),
                      const SizedBox(width: 16),
                      Text(QuranHelpers.getJuzName(juz), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    ],
                  ),
                  Text('صفحة $startPage', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
