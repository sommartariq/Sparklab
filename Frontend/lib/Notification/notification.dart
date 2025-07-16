import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize notifications
  Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
    );
  }

  // Create notification channel
  Future<void> createNotificationChannel({
    required String channelId,
    required String channelName,
    String? channelDescription,
    Importance importance = Importance.high,
  }) async {
    final AndroidNotificationChannel channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription ?? 'Default notification channel',
      importance: importance,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  // Request notification permission
  Future<void> requestNotificationPermission() async {
    final androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.requestNotificationsPermission();
  }

  // Show basic notification
  Future<void> showNotification({
    required String title,
    required String body,
    String channelId = 'default_channel',
    String channelName = 'Default Channel',
    String? channelDescription,
    String? payload,
    Importance importance = Importance.high,
    Priority priority = Priority.high,
    bool playSound = true,
    bool showWhen = true,
  }) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription ?? 'Default notifications',
      importance: importance,
      priority: priority,
      showWhen: showWhen,
      playSound: playSound,
      styleInformation: const BigTextStyleInformation(''),
    );

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  // Show payment notification (specific to your use case)
  Future<void> showPaymentNotification({
    required String vendorName,
    required double paidAmount,
    required double remainingAmount,
    required String vehicleNumber,
    bool isFullyPaid = false,
    String Function(double)? formatAmount,
  }) async {
    // Default format function if none provided
    String defaultFormatAmount(double amount) {
      return amount.toStringAsFixed(2);
    }

    final formatter = formatAmount ?? defaultFormatAmount;

    String title;
    String body;

    if (isFullyPaid) {
      title = 'Payment Completed';
      body =
          '$vendorName has fully paid Rs ${formatter(paidAmount)} for vehicle $vehicleNumber';
    } else {
      title = 'Payment Updated';
      body =
          '$vendorName paid Rs ${formatter(paidAmount)} for vehicle $vehicleNumber. Remaining: Rs ${formatter(remainingAmount)}';
    }

    await showNotification(
      title: title,
      body: body,
      channelId: 'payment_updates',
      channelName: 'Payment Updates',
      channelDescription: 'Notifications for payment updates',
      payload: vendorName,
    );
  }

  Future<void> showApprovalNotification({
    required String vendorName,
    required String vehicleNumber,
    required double fuelRate,
    required bool isApproved,
  }) async {
    final String title = isApproved ? 'Approval Revoked' : 'Approval Granted';
    final String body = isApproved
        ? '$vendorName\'s approval has been revoked for vehicle $vehicleNumber.'
        : '$vendorName has been approved for vehicle $vehicleNumber against the rate $fuelRate.';

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'approval_updates',
      'Approval Updates',
      channelDescription: 'Notifications for approval status changes',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(
        body,
        contentTitle: title,
      ),
    );

    final NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidDetails);

    await FlutterLocalNotificationsPlugin().show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000, // Unique ID
      title,
      body,
      platformChannelSpecifics,
    );
  }

  Future<void> notifyRolesOnVendorSave({
    required String vendorName,
    required String vehicleNumber,
    required bool isNew,
    required List<int> roleIds,
  }) async {
    final String title = isNew ? 'New Vendor Created' : 'Vendor Updated';
    final String body = isNew
        ? 'A new vendor "$vendorName" with vehicle $vehicleNumber has been created.'
        : 'Vendor "$vendorName" with vehicle $vehicleNumber has been updated.';

    await showNotification(
      title: title,
      body: body,
      channelId: 'vendor_updates',
      channelName: 'Vendor Creation/Update',
      channelDescription: 'Notifications for vendor creation/update',
    );
  }
}
