import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  factory NotificationService() {
    return instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<void> scheduleDailyReminder(int hour, int minute) async {
    await flutterLocalNotificationsPlugin.cancel(0);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'daily_reminder_channel',
      'تذكير الورد اليومي',
      channelDescription: 'تذكير يومي بقراءة القرآن الكريم',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'وقت قراءة القرآن 📖',
      'لا تنسَ نصيبك من القرآن الكريم اليوم. أكمل ختمتك الآن!',
      scheduledDate,
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleSmartNotifications({int sleepHour = 22}) async {
    // إشعار سورة الكهف يوم الجمعة (الساعة 9 صباحاً)
    _scheduleWeeklyNotification(
      id: 1,
      title: 'سورة الكهف 🕌',
      body: 'نور بين الجمعتين، لا تنس قراءة سورة الكهف اليوم.',
      day: DateTime.friday,
      hour: 9,
      minute: 0,
    );

    // إشعار سورة الملك قبل النوم
    _scheduleDailyNotification(
      id: 2,
      title: 'سورة الملك 🌙',
      body: 'المنجية من عذاب القبر. اقرأ سورة الملك قبل النوم.',
      hour: sleepHour,
      minute: 0,
    );

    // أذكار الصباح (الساعة 6 صباحاً)
    _scheduleDailyNotification(
      id: 3,
      title: 'أذكار الصباح ☀️',
      body: 'ابدأ يومك بذكر الله وحصّن نفسك.',
      hour: 6,
      minute: 0,
    );

    // أذكار المساء (الساعة 5 مساءً)
    _scheduleDailyNotification(
      id: 4,
      title: 'أذكار المساء 🌇',
      body: 'حصّن نفسك بأذكار المساء.',
      hour: 17,
      minute: 0,
    );
  }

  Future<void> _scheduleDailyNotification({required int id, required String title, required String body, required int hour, required int minute}) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'smart_notifications',
      'الإشعارات الذكية',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeeklyNotification({required int id, required String title, required String body, required int day, required int hour, required int minute}) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    while (scheduledDate.weekday != day) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'smart_notifications',
      'الإشعارات الذكية',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelReminder() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
