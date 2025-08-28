import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Define a top-level function for background notification handling
@pragma('vm:entry-point') // Required for background execution
void notificationTapBackground(NotificationResponse notificationResponse) {
  // Handle background notification tap
  print('background notification payload: ${notificationResponse.payload}');
  // You could also perform other tasks here, like navigating or updating data,
  // but ensure it's simple and doesn't require a UI context.
}

class NotificationService {
  // Singleton pattern for the NotificationService
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Initializes the notification plugin
  Future<void> init() async {
    // Android-specific settings
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('app_icon'); // Use your app's icon name

    // iOS-specific settings
    const DarwinInitializationSettings initializationSettingsIOS =
    DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combine settings for both platforms
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) async {
        // Handle foreground/terminated notification tap
        print('notification payload: ${notificationResponse.payload}');
      },
      // IMPORTANT: Use the top-level function here for background responses
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  // Shows a simple notification
  Future<void> showNotification(int id, String title, String body, {String? payload}) async {
    // Android notification details
    const AndroidNotificationDetails androidNotificationDetails =
    AndroidNotificationDetails(
      'mess_channel_id', // Unique channel ID
      'Mess Management Notifications', // Channel name
      channelDescription: 'Notifications for mess management activities',
      importance: Importance.max, // High importance
      priority: Priority.high,    // High priority
      showWhen: false,
    );

    // iOS notification details
    const DarwinNotificationDetails iosNotificationDetails = DarwinNotificationDetails();

    // Combine notification details for both platforms
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
      iOS: iosNotificationDetails,
    );

    // Show the notification
    await flutterLocalNotificationsPlugin.show(
      id,       // Unique ID for the notification
      title,    // Title of the notification
      body,     // Body text of the notification
      notificationDetails,
      payload: payload, // Optional payload data
    );
  }
}
