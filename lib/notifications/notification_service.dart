import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidInit);

    await _flutterLocalNotificationsPlugin.initialize(settings);

    // Always create default notification channel (non-DND)
    const AndroidNotificationChannel defaultChannel = AndroidNotificationChannel(
      'default_channel_id',
      'Default Channel',
      description: 'Standard notifications without DND bypass.',
      importance: Importance.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('alarm_sound'),
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(defaultChannel);
  }

  Future<void> createDndBypassChannel() async {
    // Request DND access
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationPolicyAccess();

    // Create DND bypass channel
    const AndroidNotificationChannel dndChannel = AndroidNotificationChannel(
      'dnd_channel_id',
      'DND Bypass Channel',
      description: 'Notifications that bypass Do Not Disturb.',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('alarm_sound'),
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      bypassDnd: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(dndChannel);
  }

  Future<bool> isDndAccessGranted() async {
    final androidPlugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await androidPlugin?.hasNotificationPolicyAccess() ?? false;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    final hasDndAccess = await isDndAccessGranted();

    final androidDetails = AndroidNotificationDetails(
      hasDndAccess ? 'dnd_channel_id' : 'default_channel_id',
      hasDndAccess ? 'DND Bypass Channel' : 'Default Channel',
      channelDescription: hasDndAccess
          ? 'Notifications that bypass DND.'
          : 'Standard notifications without DND bypass.',
      importance: hasDndAccess ? Importance.max : Importance.high,
      priority: hasDndAccess ? Priority.max : Priority.high,
      sound: RawResourceAndroidNotificationSound('alarm_sound'),
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      icon: 'ic_stat_icon'
    );

    final notificationDetails = NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
    );
  }
}
