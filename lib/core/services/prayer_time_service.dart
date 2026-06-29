import 'package:shared_preferences/shared_preferences.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';

class PrayerTimeService {
  /// Request location permissions and get current position
  static Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  /// Calculate prayer times based on coordinates and date
  static Future<PrayerTimes?> getPrayerTimes(double latitude, double longitude, DateTime date) async {
    final coordinates = Coordinates(latitude, longitude);
    
    final prefs = await SharedPreferences.getInstance();
    final methodStr = prefs.getString('calculation_method') ?? 'muslim_world_league';
    final madhabStr = prefs.getString('madhab') ?? 'shafi';
    final highLatRuleStr = prefs.getString('high_latitude_rule') ?? 'middle_of_the_night';

    CalculationMethod method = CalculationMethod.muslim_world_league;
    for (var m in CalculationMethod.values) {
      if (m.toString().split('.').last == methodStr) {
        method = m;
        break;
      }
    }

    final params = method.getParameters();

    if (madhabStr == 'hanafi') {
      params.madhab = Madhab.hanafi;
    } else {
      params.madhab = Madhab.shafi;
    }

    HighLatitudeRule rule = HighLatitudeRule.middle_of_the_night;
    for (var r in HighLatitudeRule.values) {
      if (r.toString().split('.').last == highLatRuleStr) {
        rule = r;
        break;
      }
    }
    params.highLatitudeRule = rule;

    try {
      return PrayerTimes(coordinates, DateComponents.from(date), params);
    } catch (e) {
      return null;
    }
  }

  /// Get the current or next prayer
  static Prayer? getNextPrayer(PrayerTimes prayerTimes) {
    return prayerTimes.nextPrayer();
  }
}
