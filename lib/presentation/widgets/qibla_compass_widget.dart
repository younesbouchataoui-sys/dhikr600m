import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_svg/flutter_svg.dart';

class QiblaCompassWidget extends StatefulWidget {
  final double qiblaDirection;

  const QiblaCompassWidget({super.key, required this.qiblaDirection});

  @override
  State<QiblaCompassWidget> createState() => _QiblaCompassWidgetState();
}

class _QiblaCompassWidgetState extends State<QiblaCompassWidget> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('خطأ في قراءة البوصلة');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        final double? direction = snapshot.data?.heading;

        if (direction == null) {
          return const Text('جهازك لا يدعم مستشعر البوصلة');
        }

        // Calculate Qibla angle relative to current heading
        final double qiblaAngle = (widget.qiblaDirection - direction) * (math.pi / 180);

        return Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Compass background
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        theme.primaryColor.withValues(alpha: 0.1),
                        theme.primaryColor.withValues(alpha: 0.3),
                      ],
                    ),
                    border: Border.all(color: theme.primaryColor.withValues(alpha: 0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withValues(alpha: 0.2),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // N, S, E, W markers
                      Positioned(top: 5, child: Text('ش', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold))),
                      Positioned(bottom: 5, child: Text('ج', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold))),
                      Positioned(right: 5, child: Text('ق', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold))),
                      Positioned(left: 5, child: Text('غ', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                // Compass needle (rotating)
                Transform.rotate(
                  angle: -direction * (math.pi / 180),
                  child: Icon(
                    Icons.explore,
                    size: 140,
                    color: theme.primaryColor.withValues(alpha: 0.2),
                  ),
                ),
                // Qibla needle
                Transform.rotate(
                  angle: qiblaAngle,
                  child: SvgPicture.string(
                    '''
                    <svg width="24" height="100" viewBox="0 0 24 100" fill="none" xmlns="http://www.w3.org/2000/svg">
                      <path d="M12 0L24 20H15V100H9V20H0L12 0Z" fill="#D4AF37"/>
                    </svg>
                    ''',
                    width: 24,
                    height: 100,
                  ),
                ),
                // Center dot
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'القبلة',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }
}
