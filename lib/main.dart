import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

// Top-level background message handler function required by Firebase
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // This runs when a message is received while the app is in the background or terminated.
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

void main() async {
  // Ensure framework bindings are fully initialized before communicating with native platform services
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Firebase Core within the application
  await Firebase.initializeApp();

  // Set the background messaging handler early during lifecycle execution
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const PushNotificationLabApp());
}

class PushNotificationLabApp extends StatelessWidget {
  const PushNotificationLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCM Lab Activity',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const NotificationHomeScreen(),
    );
  }
}

class NotificationHomeScreen extends StatefulWidget {
  const NotificationHomeScreen({super.key});

  @override
  State<NotificationHomeScreen> createState() => _NotificationHomeScreenState();
}

class _NotificationHomeScreenState extends State<NotificationHomeScreen> {
  String _fcmToken = "Retrieving token...";
  String _latestNotificationTitle = "No notifications received yet";
  String _latestNotificationBody = "Waiting for server trigger...";

  @override
  void initState() {
    super.initState();
    _setupPushNotifications();
  }

  Future<void> _setupPushNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // 2. Request explicit user permission for system notification displays
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print('User notification permission status: ${settings.authorizationStatus}');

    // 3. Fetch this device's unique FCM Registration Token
    String? token = await messaging.getToken();
    if (token != null) {
      setState(() {
        _fcmToken = token;
      });
      // Print token clearly to console logs for easy extraction/copying
      print("====================================================");
      print("FCM DEVICE TOKEN: $token");
      print("====================================================");
    }

    // Monitor token refresh streams if strings cycle updates during runtime
    messaging.onTokenRefresh.listen((newToken) {
      setState(() {
        _fcmToken = newToken;
      });
      print("FCM Token Refreshed: $newToken");
    });

    // 4. Handle foreground notifications safely inside the app interface stream
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received a message while app was open in the foreground!');
      if (message.notification != null) {
        setState(() {
          _latestNotificationTitle = message.notification!.title ?? "Empty Title";
          _latestNotificationBody = message.notification!.body ?? "Empty Body";
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FCM Integration Lab'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Card(
                color: Colors.blueAccent,
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    'Lab Status: Application Active',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your Device FCM Token:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SelectableText(
                _fcmToken,
                style: const TextStyle(color: Colors.grey, fontFamily: 'monospace', fontSize: 12),
              ),
              const SizedBox(height: 30),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Latest Foreground Payload Received:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.indigo),
              ),
              const SizedBox(height: 10),
              Text(
                'Title: $_latestNotificationTitle',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text('Body: $_latestNotificationBody'),
            ],
          ),
        ),
      ),
    );
  }
}