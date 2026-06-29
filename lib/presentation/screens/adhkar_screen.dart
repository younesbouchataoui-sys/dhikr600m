import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/datasources/database_helper.dart';
import '../widgets/glass_card.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  String _selectedCategory = 'صباح'; // Default to morning
  List<Map<String, dynamic>> _adhkarList = [];
  Map<int, int> _counts = {}; // Map of dhikr ID to current count
  bool _isLoading = true;
  
  // Total Tasbeeh counters
  int _totalTasbeeh = 0;
  int _tasbeehTarget = 33;

  @override
  void initState() {
    super.initState();
    _loadAdhkar();
  }

  Future<void> _loadAdhkar() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final list = await DatabaseHelper.instance.getAdhkarByCategory(_selectedCategory);
      setState(() {
        _adhkarList = list;
        _counts = {for (var item in list) item['id'] as int: 0};
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Adhkar: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _incrementDhikr(int id, int target) {
    final current = _counts[id] ?? 0;
    if (current < target) {
      HapticFeedback.lightImpact();
      setState(() {
        _counts[id] = current + 1;
        _totalTasbeeh++;
      });
      
      if (current + 1 == target) {
        HapticFeedback.heavyImpact();
      }
    }
  }

  void _resetDhikr(int id) {
    setState(() {
      final current = _counts[id] ?? 0;
      _counts[id] = 0;
      _totalTasbeeh = (_totalTasbeeh - current).clamp(0, 999999);
    });
  }

  void _incrementTotalTasbeeh() {
    HapticFeedback.lightImpact();
    setState(() {
      _totalTasbeeh++;
    });
    if (_totalTasbeeh % _tasbeehTarget == 0) {
      HapticFeedback.heavyImpact();
    }
  }

  void _resetTotalTasbeeh() {
    setState(() {
      _totalTasbeeh = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'الأذكار والتسبيح اليومي',
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Amiri'),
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
              theme.primaryColor.withValues(alpha: 0.1),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Column(
          children: [
            // Horizontal Categories list
            Container(
              height: 105,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildCategoryCard('أذكار الصباح', 'صباح', Icons.wb_sunny_rounded),
                  _buildCategoryCard('أذكار المساء', 'مساء', Icons.nights_stay_rounded),
                  _buildCategoryCard('أذكار الصلاة', 'صلاة', Icons.mosque_rounded),
                  _buildCategoryCard('أذكار النوم', 'نوم', Icons.bedtime_rounded),
                ],
              ),
            ),

            // Content Area
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: theme.primaryColor))
                  : _adhkarList.isEmpty
                      ? const Center(child: Text('لا توجد أذكار مضافة.'))
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _adhkarList.length + 1, // Add 1 for the custom electronic Tasbeeh at bottom
                          itemBuilder: (context, index) {
                            if (index == _adhkarList.length) {
                              return _buildElectronicSubhaCard();
                            }
                            
                            final item = _adhkarList[index];
                            final id = item['id'] as int;
                            final text = item['text'] as String;
                            final target = item['count'] as int;
                            final reward = item['reward'] as String?;
                            final current = _counts[id] ?? 0;
                            final isDone = current >= target;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: InkWell(
                                onTap: () => _incrementDhikr(id, target),
                                borderRadius: BorderRadius.circular(20),
                                child: Opacity(
                                  opacity: isDone ? 0.65 : 1.0,
                                  child: GlassCard(
                                    isOrnate: true,
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // Header: Counter and Reset
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Progress Indicator / Counter
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: isDone 
                                                    ? Colors.green.withValues(alpha: 0.15)
                                                    : theme.primaryColor.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(20),
                                                border: Border.all(
                                                  color: isDone ? Colors.green : theme.primaryColor,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (isDone)
                                                    const Icon(Icons.check_circle, size: 14, color: Colors.green)
                                                  else
                                                    Icon(Icons.touch_app_rounded, size: 14, color: theme.primaryColor),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    '$current / $target',
                                                    textDirection: TextDirection.ltr,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      color: isDone ? Colors.green : theme.primaryColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            
                                            // Reset Button
                                            if (current > 0)
                                              IconButton(
                                                icon: Icon(Icons.refresh_rounded, size: 20, color: theme.primaryColor.withValues(alpha: 0.6)),
                                                onPressed: () => _resetDhikr(id),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                tooltip: 'إعادة البدء لهذا الذكر',
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        
                                        // Adhkar Text
                                        Text(
                                          text,
                                          style: TextStyle(
                                            fontFamily: 'Amiri',
                                            fontSize: 20,
                                            height: 1.7,
                                            color: isDark ? Colors.white : Colors.black87,
                                          ),
                                          textAlign: TextAlign.justify,
                                        ),
                                        
                                        // Reward text
                                        if (reward != null && reward.isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFD4AF37).withValues(alpha: 0.05),
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(
                                                color: const Color(0xFFD4AF37).withValues(alpha: 0.15),
                                              ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Icon(Icons.stars_rounded, size: 14, color: Color(0xFFD4AF37)),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    reward,
                                                    style: theme.textTheme.bodySmall?.copyWith(
                                                      color: const Color(0xFFD4AF37),
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, String category, IconData icon) {
    final theme = Theme.of(context);
    final isSelected = _selectedCategory == category;

    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () {
          if (_selectedCategory != category) {
            setState(() {
              _selectedCategory = category;
            });
            _loadAdhkar();
          }
        },
        child: GlassCard(
          padding: const EdgeInsets.all(10),
          color: isSelected 
              ? theme.primaryColor.withValues(alpha: 0.25)
              : theme.cardColor.withValues(alpha: 0.4),
          isOrnate: isSelected,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon, 
                color: isSelected ? const Color(0xFFD4AF37) : theme.primaryColor, 
                size: 26,
              ),
              const SizedBox(height: 6),
              Text(
                title, 
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFFD4AF37) : theme.textTheme.bodyMedium?.color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildElectronicSubhaCard() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 30.0),
      child: GlassCard(
        isOrnate: true,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.radio_button_checked, size: 16, color: Color(0xFFD4AF37)),
                    SizedBox(width: 8),
                    Text(
                      'المسبحة الإلكترونية الحرة',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                DropdownButton<int>(
                  value: _tasbeehTarget,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _tasbeehTarget = val;
                      });
                    }
                  },
                  items: [33, 99, 100, 1000].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('دورة $value'),
                    );
                  }).toList(),
                  underline: const SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Large circular Subha button
            GestureDetector(
              onTap: _incrementTotalTasbeeh,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: CircularProgressIndicator(
                      value: (_totalTasbeeh % _tasbeehTarget) / _tasbeehTarget,
                      strokeWidth: 10,
                      backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                    ),
                  ),
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.primaryColor.withValues(alpha: 0.05),
                      border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$_totalTasbeeh',
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        Text(
                          'اضغط للتسبيح',
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 10, color: theme.primaryColor.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Total counter reset
            ElevatedButton.icon(
              onPressed: _resetTotalTasbeeh,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('تصفير عداد المسبحة', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                foregroundColor: theme.primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.primaryColor.withValues(alpha: 0.2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
