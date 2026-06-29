import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/models/ibnashir_models.dart';

class IbnAshirBookScreen extends StatefulWidget {
  final IbnAshirBook book;
  final String? initialSectionId;

  const IbnAshirBookScreen({
    super.key,
    required this.book,
    this.initialSectionId,
  });

  @override
  State<IbnAshirBookScreen> createState() => _IbnAshirBookScreenState();
}

class _IbnAshirBookScreenState extends State<IbnAshirBookScreen> {
  bool _isDistractionFree = false;

  void _toggleDistractionFree() {
    setState(() {
      _isDistractionFree = !_isDistractionFree;
    });
    if (_isDistractionFree) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تفعيل وضع القراءة. انقر مرتين للعودة.', textAlign: TextAlign.center),
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: _isDistractionFree ? null : AppBar(
          elevation: 0,
          backgroundColor: widget.book.color,
          foregroundColor: Colors.white,
          title: Text(widget.book.title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Amiri')),
          centerTitle: true,
        ),
        body: GestureDetector(
          onDoubleTap: _toggleDistractionFree,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.scaffoldBackgroundColor,
                  Color.lerp(theme.scaffoldBackgroundColor, widget.book.color, 0.05)!,
                  theme.scaffoldBackgroundColor,
                ],
              ),
            ),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 16), // Reduced margin
              children: widget.book.parts.map((part) => _PartCard(
                part: part,
                bookColor: widget.book.color,
                initialSectionId: widget.initialSectionId,
              )).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartCard extends StatefulWidget {
  final IbnAshirPart part;
  final Color bookColor;
  final String? initialSectionId;

  const _PartCard({
    required this.part,
    required this.bookColor,
    this.initialSectionId,
  });

  @override
  State<_PartCard> createState() => _PartCardState();
}

class _PartCardState extends State<_PartCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSectionId != null) {
      _expanded = widget.part.chapters.any(
        (chapter) => chapter.sections.any((section) => section.id == widget.initialSectionId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.bookColor.withOpacity(0.18)),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            onTap: () => setState(() => _expanded = !_expanded),
            leading: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: widget.bookColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.bookmark_outline, color: widget.bookColor, size: 18),
            ),
            title: Text(
              widget.part.title,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text(
              widget.part.description,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: widget.bookColor),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 12), // Reduced margin
              child: Column(
                children: widget.part.chapters.map((chapter) => _ChapterCard(
                  chapter: chapter,
                  bookColor: widget.bookColor,
                  initialSectionId: widget.initialSectionId,
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatefulWidget {
  final IbnAshirChapter chapter;
  final Color bookColor;
  final String? initialSectionId;

  const _ChapterCard({
    required this.chapter,
    required this.bookColor,
    this.initialSectionId,
  });

  @override
  State<_ChapterCard> createState() => _ChapterCardState();
}

class _ChapterCardState extends State<_ChapterCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSectionId != null) {
      _expanded = widget.chapter.sections.any(
        (section) => section.id == widget.initialSectionId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 4), // Reduced margin
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.bookColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          ListTile(
            dense: true,
            onTap: () => setState(() => _expanded = !_expanded),
            leading: Icon(Icons.menu_book, color: widget.bookColor, size: 16),
            title: Text(
              widget.chapter.title,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more, size: 16, color: widget.bookColor),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                children: widget.chapter.sections.map((section) => _SectionCard(
                  section: section,
                  bookColor: widget.bookColor,
                  initialSectionId: widget.initialSectionId,
                )).toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatefulWidget {
  final IbnAshirSection section;
  final Color bookColor;
  final String? initialSectionId;

  const _SectionCard({
    required this.section,
    required this.bookColor,
    this.initialSectionId,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _isHighlighted = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSectionId == widget.section.id) {
      _isHighlighted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 800),
              alignment: 0.2,
              curve: Curves.easeInOutCubic,
            );
          }
        });
        Future.delayed(const Duration(milliseconds: 2500), () {
          if (mounted) {
            setState(() {
              _isHighlighted = false;
            });
          }
        });
      });
    }
  }

  Future<void> _copyToClipboard() async {
    final cleanText = widget.section.content
        .replaceAll('**', '')
        .replaceAll('📜 **المتن (نظم ابن عاشر)**', '')
        .trim();
    await Clipboard.setData(ClipboardData(text: cleanText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ النص بنجاح'), duration: Duration(seconds: 1)),
    );
  }

  String _getSectionTypeName(SectionType type) {
    switch (type) {
      case SectionType.matn:
        return '📜 نظم المتن';
      case SectionType.definition:
        return '🔍 الشرح والتحليل اللغوي';
      case SectionType.evidence:
        return '📖 الأدلة الشرعية والترجيح';
      case SectionType.scholars:
        return '📚 أقوال المذاهب المعتمدة';
      case SectionType.summary:
        return '🏆 الخلاصة والفوائد المستخرجة';
      case SectionType.contemporary:
        return '✨ نوازل ومسائل معاصرة';
      case SectionType.references:
        return '📚 المصادر والمراجع';
    }
  }

  Color _getSectionColor(SectionType type) {
    switch (type) {
      case SectionType.matn:
        return const Color(0xFFD4AF37); // Metallic gold
      case SectionType.definition:
        return const Color(0xFF0F766E); // Satin Emerald Teal
      case SectionType.evidence:
        return const Color(0xFF1D4ED8); // Royal Sapphire Blue
      case SectionType.scholars:
        return const Color(0xFF6D28D9); // Imperial Royal Purple
      case SectionType.summary:
        return const Color(0xFFB45309); // Dark Copper Amber
      case SectionType.contemporary:
        return const Color(0xFFDB2777); // Velvet Rose Pink
      case SectionType.references:
        return const Color(0xFF4B5563); // Platinum Grey
    }
  }

  IconData _getSectionIcon(SectionType type) {
    switch (type) {
      case SectionType.matn:
        return Icons.format_quote;
      case SectionType.definition:
        return Icons.lightbulb_outline;
      case SectionType.evidence:
        return Icons.gavel_outlined;
      case SectionType.scholars:
        return Icons.account_balance_outlined;
      case SectionType.summary:
        return Icons.verified_outlined;
      case SectionType.contemporary:
        return Icons.public_outlined;
      case SectionType.references:
        return Icons.library_books_outlined;
    }
  }

  Color _getBodyTextColor(SectionType type, ThemeData theme) {
    final baseColor = _getSectionColor(type);
    final isDark = theme.brightness == Brightness.dark;
    final defaultTextColor = theme.textTheme.bodyMedium?.color ?? (isDark ? Colors.white : Colors.black);
    // Lerp with 75% default text color and 25% base color for subtle premium tint
    return Color.lerp(defaultTextColor, baseColor, isDark ? 0.25 : 0.20)!;
  }

  Color _getKeywordColor(SectionType type, ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    // Luxury gold for dark theme, and rich copper/bronze for light theme
    return isDark ? const Color(0xFFFFD700) : const Color(0xFFD97706);
  }

  List<TextSpan> _buildStyledSpans(String text, TextStyle defaultStyle, Color primaryColor, ThemeData theme) {
    final List<TextSpan> spans = [];
    final RegExp exp = RegExp(
      r'(\{.*?\})|' // 1: Verses (Quran)
      r'(\*\*.*?\*\*)|' // 2: Matn keywords
      r'(«.*?»)|' // 3: Hadith Quotes
      r'(قول الإمام مالك[^:\n]*:|مذهب مالك[^:\n]*:|مشهور المذهب[^:\n]*:|قال الإمام مالك[^:\n]*:|قال مالك[^:\n]*:)|' // 4: Imam Malik
      r'((?:قال|يقول|نص|حكى)\s+(?:الإمام|العلامة|الشيخ|ابن)?\s*[^:\n]+:)|' // 5: Scholars
      r'(التعريف\s*[^:\n]*:|لغة:|اصطلاحا:|القول\s+ال[^:\n]+:)|' // 6: Definitions
      r'(الدليل[^:\n]*:|واستدلوا[^:\n]*:|الأدلة[^:\n]*:)|' // 7: Evidences
      r'(الراجح[^:\n]*:|المعتمد[^:\n]*:|الخلاصة[^:\n]*:)' // 8: Ar-Rajih
    );
    int lastIndex = 0;

    for (final Match m in exp.allMatches(text)) {
      if (m.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, m.start)));
      }

      final matchedText = m.group(0)!;
      if (m.group(1) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(fontFamily: 'Amiri', color: const Color(0xFFC5A059), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(2) != null) {
        spans.add(TextSpan(
          text: matchedText.substring(2, matchedText.length - 2),
          style: defaultStyle.copyWith(fontWeight: FontWeight.bold, color: _getKeywordColor(widget.section.type, theme)),
        ));
      } else if (m.group(3) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(fontFamily: 'Amiri', color: const Color(0xFF10B981), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(4) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(color: const Color(0xFFB45309), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(5) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(color: const Color(0xFF6D28D9), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(6) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(color: const Color(0xFF0F766E), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(7) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(color: const Color(0xFF2563EB), fontWeight: FontWeight.bold),
        ));
      } else if (m.group(8) != null) {
        spans.add(TextSpan(
          text: matchedText,
          style: defaultStyle.copyWith(color: const Color(0xFFE11D48), fontWeight: FontWeight.bold),
        ));
      } else {
        spans.add(TextSpan(text: matchedText));
      }

      lastIndex = m.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMatn = widget.section.type == SectionType.matn;
    final sectionColor = _getSectionColor(widget.section.type);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 6), // Reduced margin
      decoration: BoxDecoration(
        color: _isHighlighted
            ? widget.bookColor.withOpacity(0.12)
            : theme.cardColor.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isHighlighted
              ? Colors.amber.shade600
              : widget.bookColor.withOpacity(0.15),
          width: _isHighlighted ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: widget.bookColor.withOpacity(0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(_getSectionIcon(widget.section.type), size: 16, color: sectionColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getSectionTypeName(widget.section.type),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: sectionColor,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _copyToClipboard,
                  child: Icon(Icons.copy, size: 18, color: theme.hintColor),
                ),
              ],
            ),
          ),
          // Section Content
          if (isMatn)
            _buildMatnContent(widget.section.content, widget.bookColor, theme)
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), // Optimized padding
              child: RichText(
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                text: TextSpan(
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 16,
                    height: 1.7,
                    color: _getBodyTextColor(widget.section.type, theme),
                  ),
                  children: _buildStyledSpans(
                    widget.section.content,
                    theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      color: _getBodyTextColor(widget.section.type, theme),
                    ) ?? const TextStyle(),
                    widget.bookColor,
                    theme,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMatnContent(String content, Color color, ThemeData theme) {
    final cleanContent = content
        .replaceAll('📜 **المتن (نظم ابن عاشر)**', '')
        .replaceAll('📜 المتن (نظم ابن عاشر)', '')
        .trim();

    final isDark = theme.brightness == Brightness.dark;
    // Luxury gold color for the poem text
    final matnTextColor = isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8), // Reduced margin
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            color.withOpacity(0.08),
            color.withOpacity(0.01),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1.0),
      ),
      child: Column(
        children: [
          Text(
            '۞ ۞ ۞',
            style: TextStyle(color: color.withOpacity(0.4), fontSize: 13, letterSpacing: 4),
          ),
          const SizedBox(height: 8),
          Text(
            cleanContent,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontFamily: 'Amiri',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: matnTextColor,
              height: 2.0,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '۞ ۞ ۞',
            style: TextStyle(color: color.withOpacity(0.4), fontSize: 13, letterSpacing: 4),
          ),
        ],
      ),
    );
  }
}
