import 'dart:io';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../presentation/widgets/ayah_share_card.dart';

class ShareHelper {
  static Future<void> shareAyah({
    required String text,
    required String surahName,
    int? ayahNumber,
  }) async {
    final screenshotController = ScreenshotController();
    
    // We capture the widget off-screen
    final uint8list = await screenshotController.captureFromWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AyahShareCard(
          text: text,
          surahName: surahName,
          ayahNumber: ayahNumber,
        ),
      ),
      delay: const Duration(milliseconds: 100),
      pixelRatio: 2.0,
    );

    // Save to temp directory
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/ayah_share.png').create();
    await file.writeAsBytes(uint8list);

    // Share via share_plus
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'تلاوة من سورة $surahName\n$text\n\nتمت المشاركة عبر تطبيق Dhikr',
    );
  }
}
