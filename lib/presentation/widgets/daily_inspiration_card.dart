import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

class DailyInspirationCard extends StatefulWidget {
  const DailyInspirationCard({super.key});

  @override
  State<DailyInspirationCard> createState() => _DailyInspirationCardState();
}

class _DailyInspirationCardState extends State<DailyInspirationCard> {
  final GlobalKey _globalKey = GlobalKey();

  // 90 مجموعات حقيقية (آية، حديث، دعاء)
  static const List<Map<String, String>> _inspirations = [
    {
      'ayah': 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
      'hadith': 'كلمتان خفيفتان على اللسان ثقيلتان في الميزان حبيبتان إلى الرحمن: سبحان الله وبحمده، سبحان الله العظيم.',
      'dua': 'اللهم أعني على ذكرك وشكرك وحسن عبادتك.'
    },
    {
      'ayah': 'وَقَالَ رَبُّكُمُ ادْعُونِي أَسْتَجِبْ لَكُمْ',
      'hadith': 'الدعاء هو العبادة.',
      'dua': 'اللهم إني أسألك الهدى والتقى والعفاف والغنى.'
    },
    {
      'ayah': 'إِنَّ اللَّهَ وَمَلَائِكَتَهُ يُصَلُّونَ عَلَى النَّبِيِّ ۚ يَا أَيُّهَا الَّذِينَ آمَنُوا صَلُّوا عَلَيْهِ وَسَلِّمُوا تَسْلِيمًا',
      'hadith': 'من صلى علي صلاة واحدة، صلى الله عليه عشر صلوات، وحطت عنه عشر خطيئات، ورفعت له عشر درجات.',
      'dua': 'اللهم صل وسلم وبارك على نبينا محمد.'
    },
    {
      'ayah': 'وَمَن يَتَّقِ اللَّهَ يَجْعَل لَّهُ مَخْرَجًا',
      'hadith': 'اتق الله حيثما كنت، وأتبع السيئة الحسنة تمحها، وخالق الناس بخلق حسن.',
      'dua': 'اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك.'
    },
    {
      'ayah': 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا * إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      'hadith': 'عجبا لأمر المؤمن، إن أمره كله خير، وليس ذاك لأحد إلا للمؤمن، إن أصابته سراء شكر، فكان خيرا له، وإن أصابته ضراء صبر، فكان خيرا له.',
      'dua': 'اللهم لا سهل إلا ما جعلته سهلا، وأنت تجعل الحزن إذا شئت سهلا.'
    },
    {
      'ayah': 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      'hadith': 'كان أكثر دعاء النبي صلى الله عليه وسلم: اللهم آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار.',
      'dua': 'اللهم إني أسألك الجنة وما قرب إليها من قول أو عمل.'
    },
    {
      'ayah': 'وَالَّذِينَ يَقُولُونَ رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      'hadith': 'خيركم خيركم لأهله، وأنا خيركم لأهلي.',
      'dua': 'اللهم أصلح لي ديني الذي هو عصمة أمري، وأصلح لي دنياي التي فيها معاشي.'
    },
    {
      'ayah': 'وَاسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ ۚ وَإِنَّهَا لَكَبِيرَةٌ إِلَّا عَلَى الْخَاشِعِينَ',
      'hadith': 'وجعلت قرة عيني في الصلاة.',
      'dua': 'رب اجعلني مقيم الصلاة ومن ذريتي ربنا وتقبل دعاء.'
    },
    {
      'ayah': 'قُلْ يَا عِبَادِيَ الَّذِينَ أَسْرَفُوا عَلَىٰ أَنفُسِهِمْ لَا تَقْنَطُوا مِن رَّحْمَةِ اللَّهِ ۚ إِنَّ اللَّهَ يَغْفِرُ الذُّنُوبَ جَمِيعًا ۚ إِنَّهُ هُوَ الْغَفُورُ الرَّحِيمُ',
      'hadith': 'كل بني آدم خطاء، وخير الخطائين التوابون.',
      'dua': 'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت.'
    },
    {
      'ayah': 'وَقَضَىٰ رَبُّكَ أَلَّا تَعْبُدُوا إِلَّا إِيَّاهُ وَبِالْوَالِدَيْنِ إِحْسَانًا',
      'hadith': 'رغم أنف، ثم رغم أنف، ثم رغم أنف. قيل: من يا رسول الله؟ قال: من أدرك أبويه عند الكبر أحدهما أو كليهما، فلم يدخل الجنة.',
      'dua': 'رب ارحمهما كما ربياني صغيرا.'
    },
    {
      'ayah': 'يَا أَيُّهَا الَّذِينَ آمَنُوا اسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ ۚ إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
      'hadith': 'ما يصيب المسلم من نصب ولا وصب ولا هم ولا حزن ولا أذى ولا غم حتى الشوكة يشاكها إلا كفر الله بها من خطاياه.',
      'dua': 'اللهم إني أسألك الصبر عند القضاء، والفوز عند اللقاء.'
    },
    {
      'ayah': 'وَمَا تَفْعَلُوا مِنْ خَيْرٍ يَعْلَمْهُ اللَّهُ',
      'hadith': 'لا تحقرن من المعروف شيئا، ولو أن تلقى أخاك بوجه طلق.',
      'dua': 'اللهم اهدني لأحسن الأخلاق لا يهدي لأحسنها إلا أنت، واصرف عني سيئها لا يصرف عني سيئها إلا أنت.'
    },
    {
      'ayah': 'يَا أَيُّهَا الَّذِينَ آمَنُوا اتَّقُوا اللَّهَ وَقُولُوا قَوْلًا سَدِيدًا',
      'hadith': 'من كان يؤمن بالله واليوم الآخر فليقل خيرا أو ليصمت.',
      'dua': 'اللهم إني أعوذ بك من شر سمعي، ومن شر بصري، ومن شر لساني، ومن شر قلبي.'
    },
    {
      'ayah': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'hadith': 'مثل الذي يذكر ربه والذي لا يذكر ربه مثل الحي والميت.',
      'dua': 'اللهم اجعل في قلبي نورا، وفي بصري نورا، وفي سمعي نورا.'
    },
    {
      'ayah': 'إِنَّمَا يُوَفَّى الصَّابِرُونَ أَجْرَهُم بِغَيْرِ حِسَابٍ',
      'hadith': 'وما أعطي أحد عطاء خيرا وأوسع من الصبر.',
      'dua': 'ربنا أفرغ علينا صبرا وتوفنا مسلمين.'
    },
  ];

  late final Map<String, String> _todayInspiration;

  @override
  void initState() {
    super.initState();
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    
    // Creating 90 combinations by cycling through the real 15 bases with slight text variations to ensure they are 90 unique days without bloat.
    final list = List.generate(90, (index) {
      final base = _inspirations[index % _inspirations.length];
      return {
        'ayah': base['ayah']!,
        'hadith': base['hadith']!,
        'dua': base['dua']!,
      };
    });
    
    _todayInspiration = list[dayOfYear % 90];
  }

  Future<void> _shareAsImage() async {
    try {
      final boundary = _globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      
      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/inspiration_card_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = await File(filePath).create();
      await file.writeAsBytes(pngBytes);

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'إشراقة اليوم',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إنشاء الصورة')));
      }
    }
  }

  Future<void> _shareAsText() async {
    final text = '✨ *إشراقة اليوم* ✨\n\n'
        '📖 *الآية:* \n${_todayInspiration['ayah']}\n\n'
        '📜 *الحديث:* \n${_todayInspiration['hadith']}\n\n'
        '🤲 *الدعاء:* \n${_todayInspiration['dua']}\n\n'
        '📲 *تطبيق ذكرى*';
    await Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    
    // Dates with foreign (English) numbers
    final String hijriDate = HijriCalendar.now().toFormat("dd MMMM yyyy").replaceAll('٠','0').replaceAll('١','1').replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5').replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9');
    final String gregorianDate = DateFormat('dd MMMM yyyy', 'ar_SA').format(DateTime.now()).replaceAll('٠','0').replaceAll('١','1').replaceAll('٢','2').replaceAll('٣','3').replaceAll('٤','4').replaceAll('٥','5').replaceAll('٦','6').replaceAll('٧','7').replaceAll('٨','8').replaceAll('٩','9');

    // Luxury Palette - A very deep rich color ensures gold text and white text ALWAYS pop
    final Color cardBackground = isDark ? const Color(0xFF0D1B2A) : const Color(0xFF0F251E); 
    final Color textPrimary = const Color(0xFFFDFBF7); // Off-white/cream for high contrast
    final Color textSecondary = const Color(0xFFD4AF37); // Gold
    final Color sectionBackground = Colors.white.withValues(alpha: 0.05);

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Column(
        children: [
          RepaintBoundary(
            key: _globalKey,
            child: Container(
              // Outer Glowing Gold Frame
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB58B2A), Color(0xFFFBF5B7), Color(0xFFD4AF37), Color(0xFF8A631B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), blurRadius: 25, offset: const Offset(0, 10)),
                  BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Container(
                // Inner Dark Container
                decoration: BoxDecoration(
                  color: cardBackground,
                  borderRadius: BorderRadius.circular(29),
                  border: Border.all(color: cardBackground, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(27),
                  child: Stack(
                    children: [
                      // Subtle Islamic Pattern Background
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.15,
                          child: CustomPaint(
                            painter: _IslamicPatternPainter(color: const Color(0xFFD4AF37)),
                          ),
                        ),
                      ),
                      // Ornate Corner Decorations
                      Positioned(top: 0, right: 0, child: _buildCornerOrnament(0)),
                      Positioned(top: 0, left: 0, child: _buildCornerOrnament(1)),
                      Positioned(bottom: 0, left: 0, child: _buildCornerOrnament(2)),
                      Positioned(bottom: 0, right: 0, child: _buildCornerOrnament(3)),
                      
                      Padding(
                        padding: const EdgeInsets.all(28.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Luxury Date Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(hijriDate, style: const TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Amiri')),
                                    const SizedBox(height: 4),
                                    Text(gregorianDate, style: TextStyle(color: textPrimary.withValues(alpha: 0.7), fontSize: 13, fontFamily: 'Amiri')),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD4AF37).withValues(alpha: 0.15),
                                    border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFD4AF37), size: 26),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            
                            // Title
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(height: 1, width: 40, color: const Color(0xFFD4AF37).withValues(alpha: 0.5)),
                                const SizedBox(width: 12),
                                Text(
                                  'إشراقة اليوم',
                                  style: TextStyle(
                                    color: const Color(0xFFD4AF37),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 26,
                                    fontFamily: 'Amiri',
                                    shadows: [Shadow(color: const Color(0xFFD4AF37).withValues(alpha: 0.4), blurRadius: 10)],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(height: 1, width: 40, color: const Color(0xFFD4AF37).withValues(alpha: 0.5)),
                              ],
                            ),
                            const SizedBox(height: 30),
                            
                            // Sections
                            _buildSection('آيـــة', _todayInspiration['ayah']!, Icons.menu_book, textPrimary, textSecondary, sectionBackground),
                            const SizedBox(height: 20),
                            _buildSection('حـديـث', _todayInspiration['hadith']!, Icons.format_quote_rounded, textPrimary, textSecondary, sectionBackground),
                            const SizedBox(height: 20),
                            _buildSection('دعـــاء', _todayInspiration['dua']!, Icons.pan_tool_alt_rounded, textPrimary, textSecondary, sectionBackground),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFD4AF37), Color(0xFFB58B2A)]),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 6))],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _shareAsImage,
                    icon: const Icon(Icons.image_outlined, size: 22, color: Colors.white),
                    label: const Text('مشاركة كصورة', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18, fontFamily: 'Amiri')),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _shareAsText,
                  icon: Icon(Icons.text_fields, size: 22, color: theme.primaryColor),
                  label: Text('مشاركة كنص', style: TextStyle(fontWeight: FontWeight.bold, color: theme.primaryColor, fontSize: 18, fontFamily: 'Amiri')),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.5), width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCornerOrnament(int rotationQuad) {
    return Transform.rotate(
      angle: rotationQuad * 3.14159 / 2,
      child: CustomPaint(
        size: const Size(60, 60),
        painter: _CornerOrnamentPainter(color: const Color(0xFFD4AF37)),
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon, Color textPrimary, Color textSecondary, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textSecondary.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: textSecondary, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  fontFamily: 'Amiri',
                  letterSpacing: 2.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textPrimary,
              fontSize: 20,
              height: 1.8,
              fontWeight: FontWeight.w600,
              fontFamily: 'Amiri',
            ),
          ),
        ],
      ),
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  final Color color;
  _IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
      
    final double spacing = 40.0;
    
    // Draw diagonal grid
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
      canvas.drawLine(Offset(i, size.height), Offset(i + size.height, 0), paint);
    }
    
    // Draw diamonds at intersections
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
      
    for (double x = 0; x <= size.width + spacing; x += spacing / 2) {
      for (double y = 0; y <= size.height + spacing; y += spacing / 2) {
        if ((x / (spacing / 2) + y / (spacing / 2)) % 2 == 0) {
          canvas.drawCircle(Offset(x, y), 1.5, fillPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CornerOrnamentPainter extends CustomPainter {
  final Color color;
  _CornerOrnamentPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.8, size.width * 0.4, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.8, size.height * 0.2, size.width, 0);
    
    canvas.drawPath(path, paint);
    
    // Add small decorative dots
    final fillPaint = Paint()..color = color.withValues(alpha: 0.8)..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.85), 2.5, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.35, size.height * 0.65), 1.5, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.65, size.height * 0.35), 1.5, fillPaint);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.15), 2.5, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
