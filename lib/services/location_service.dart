import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// identifying notifcation type
const AndroidNotificationChannel proximityChannel = AndroidNotificationChannel(
  'proximity_alert', // id
  'Proximity Alerts', // title
  description: 'Notifications for nearby danger zones', // description
  importance: Importance.max,
);

const AndroidNotificationChannel foregroundChannel = AndroidNotificationChannel(
  'foreground_notifications', // id
  'Foreground Notifications', // name
  description: 'Notifications shown while the app is open', // description
  importance: Importance.max,
);

class ProximityService {
  ProximityService._();
  static final ProximityService instance = ProximityService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  Timer? _timer;
  bool _isChecking = false;

  // prepearing local notifcation service
  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings);

    // recording channels for androids
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(proximityChannel);

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(foregroundChannel);
  }

  void startMonitoring() {
    stopMonitoring();
    _timer = Timer.periodic(const Duration(minutes: 5), (timer) {
      checkProximity();
    });
    print("Proximity monitoring started.");
  }

  void stopMonitoring() {
    _timer?.cancel();
    print("Proximity monitoring stopped.");
  }

  // main fun for checking
  Future<void> checkProximity() async {
    if (_isChecking) return;
    _isChecking = true;
    print("Checking for nearby danger zones...");

    try {
      // getting user current location
      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      // importing dangrous area from the server
      final url = Uri.parse(
          'http://192.168.1.133/safezone/api/zones_list.php'); // Same in main
      final response = await http.get(url);
      if (response.statusCode != 200) return;

      final List<dynamic> zones = jsonDecode(response.body);
      if (zones.isEmpty) return;

      // checking the distance and alerting notifcation
      for (var zone in zones) {
        final lat = double.tryParse(zone['lat'].toString());
        final lng = double.tryParse(zone['lng'].toString());

        if (lat != null && lng != null) {
          final distance = Geolocator.distanceBetween(
              position.latitude, position.longitude, lat, lng);
          if (distance <= 2000) {
            //2000 km
            _showProximityAlert();
            break; // stop searching in the near danger zone
          }
        }
      }
    } catch (e) {
      print("Error in proximity check: $e");
    } finally {
      _isChecking = false;
    }
  }

  // Fun for inside notification
  Future<void> _showProximityAlert() async {
    final NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
            proximityChannel.id, proximityChannel.name,
            channelDescription: proximityChannel.description,
            priority: Priority.high,
            importance: Importance.max));

    await _notifications.show(
      0,
      'Danger Zone Alert',
      'You are within 2km of a reported danger zone. Please be cautious.',
      details,
    );
    print("Proximity alert shown!");
  }

  Future<void> showForegroundNotification(
      {required String title, required String body}) async {
    final NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
            foregroundChannel.id, foregroundChannel.name,
            channelDescription: foregroundChannel.description,
            priority: Priority.high,
            importance: Importance.max));

    await _notifications.show(
      1,
      title,
      body,
      details,
    );
  }
}
