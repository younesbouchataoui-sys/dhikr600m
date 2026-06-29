import re

with open('lib/presentation/screens/home_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

start_marker = '                // Top Bar: Greeting + Actions'
end_marker = '                const SizedBox(height: 40),\n              ],\n'

new_block = '''                // Top Bar: Actions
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
                                Text('الفهرس', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Amiri')),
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
                    if (state is QuranLoaded && state.lastReadPage > 1) {
                      final double progress = state.lastReadPage / 604.0;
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
                                  Text('${percentage}%', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 16)),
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
                                      'توقفت عند الصفحة ${state.lastReadPage}', 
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
                    Expanded(child: _buildLuxuryMenuItem(context, context.translate('mushaf').split(' ')[0], Icons.format_list_numbered_rtl_outlined, () => Navigator.push(context, _createLuxuryRoute(const IndexScreen())))),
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
'''

start_idx = content.find(start_marker)
end_idx = content.find(end_marker)

if start_idx == -1 or end_idx == -1:
    print('Markers not found')
    print('start:', start_idx, 'end:', end_idx)
else:
    end_idx += len(end_marker)
    new_content = content[:start_idx] + new_block + content[end_idx:]
    with open('lib/presentation/screens/home_screen.dart', 'w', encoding='utf-8') as f:
        f.write(new_content)
    print('Successfully updated home_screen.dart')
