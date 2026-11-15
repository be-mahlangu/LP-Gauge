import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'lpg_error_handling.dart';
import 'lpg_local_notification_service.dart';
import 'lpg_notification_threshold.dart';

class AndroidLpgLocalNotificationService
    implements LpgLocalNotificationService {
  AndroidLpgLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'lpg_low_gas_warnings';
  static const String _channelName = 'Low gas warnings';
  static const String _channelDescription =
      'Warnings about estimated LPG remaining levels.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    try {
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (_) {}
  }

  @override
  Future<LpgNotificationDeliveryResult> showThresholdNotification(
    LpgNotificationThreshold threshold,
  ) async {
    try {
      await initialize();
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.requestNotificationsPermission();
      final permission = await androidPlugin?.areNotificationsEnabled();
      if (permission == false) {
        return LpgNotificationDeliveryResult.permissionDenied;
      }

      await _plugin.show(
        threshold.storageValue,
        threshold.title,
        threshold.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
      return LpgNotificationDeliveryResult.delivered;
    } catch (_) {
      return LpgNotificationDeliveryResult.failed;
    }
  }

  @override
  Future<void> dismissThresholdNotifications() async {
    try {
      for (final threshold in LpgNotificationThreshold.values) {
        await _plugin.cancel(threshold.storageValue);
      }
    } catch (e) {
      LpgErrorLogger.logTechnicalError(
        'AndroidLpgLocalNotificationService.dismissThresholdNotifications',
        e.toString(),
      );
    }
  }
}
