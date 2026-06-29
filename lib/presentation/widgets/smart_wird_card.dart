import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'glass_card.dart';

class SmartWirdCard extends StatelessWidget {
  final void Function(int? targetPage) onTap;

  const SmartWirdCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final hNow = HijriCalendar.now();

    String title = '';
    String subtitle = '';
    IconData iconData = Icons.menu_book;

    int? targetPage;

    if (now.weekday == DateTime.friday) {
      title = 'يوم الجمعة';
      subtitle = 'نور بين الجمعتين.. لا تنس قراءة سورة الكهف';
      iconData = Icons.wb_twighlight;
      targetPage = 293;
    } else if (hNow.hMonth == 9) { // Ramadan
      title = 'نفحات رمضانية';
      subtitle = 'ضاعف حسناتك واقرأ المزيد من الورد اليومي!';
      iconData = Icons.nightlight_round;
    } else {
      // Suggesting something based on time of day
      if (now.hour >= 5 && now.hour < 12) {
        title = 'ورد الصباح';
        subtitle = 'ابدأ يومك ببركة.. اقرأ ما تيسر من سورة يس';
        iconData = Icons.wb_sunny;
        targetPage = 440;
      } else if (now.hour >= 18 || now.hour < 5) {
        title = 'ورد المساء';
        subtitle = 'اختم يومك بالسكينة.. اقرأ سورة الملك المنجية';
        iconData = Icons.nights_stay;
        targetPage = 562;
      } else {
        title = 'الورد الموصى به';
        subtitle = 'خير الأعمال أدومها وإن قل، اقرأ وردك الآن';
        iconData = Icons.spa;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: InkWell(
        onTap: () => onTap(targetPage),
        borderRadius: BorderRadius.circular(20),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          color: const Color(0xFFD4AF37).withValues(alpha: 0.1),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: const Color(0xFFD4AF37), size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFD4AF37),
                        fontFamily: 'Amiri',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodyLarge?.color?.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Color(0xFFD4AF37), size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
