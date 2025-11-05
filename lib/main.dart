import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/news_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile.dart';
import 'screens/buyers_guide.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:flutter/services.dart' show SystemNavigator, Clipboard, ClipboardData;
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import 'services/api_service.dart';

// Local notifications plugin (used to display notifications when app is foreground)
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

/// Handle background messages from FCM
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use other Firebase services in the background, such as Firestore,
  // make sure you call `Firebase.initializeApp()` before using them.
  await Firebase.initializeApp();

  try {
    final notification = message.notification;
    if (notification != null) {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'default_channel',
        'Default',
        channelDescription: 'General notifications',
        importance: Importance.max,
        priority: Priority.high,
      );
      const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
      await flutterLocalNotificationsPlugin.show(message.hashCode, notification.title, notification.body, platformDetails);
    }
  } catch (_) {
    // ignore errors in background handler
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize local notifications
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Set background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        // Force white surfaces so cards, scaffold and bottom navigation are white
        scaffoldBackgroundColor: Colors.white,
  // cardTheme type may differ across Flutter SDK versions; set cardColor for compatibility
  cardColor: Colors.white,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 0),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: Colors.white, selectedItemColor: Colors.green, unselectedItemColor: Colors.black54),
        // dialogTheme typed name differs across SDKs; use dialogBackgroundColor and dialogTheme settings
        dialogBackgroundColor: Colors.white,
        dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)))),
      ),
      initialRoute: '/',
      routes: {
        '/': (ctx) => const ApiStatusGate(),
  '/home': (ctx) => const HomeScreen(),
  '/news': (ctx) => const NewsScreen(),
  '/notifications': (ctx) => const NotificationScreen(),
      '/profile': (ctx) => const ProfileScreen(),
      '/buyers_guide': (ctx) => const BuyersGuideScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/register': (ctx) => const RegisterScreen(),
      },
    );
  }
}

/// Widget that checks api status and either shows the app or forces an update alert.
class ApiStatusGate extends StatefulWidget {
  const ApiStatusGate({Key? key}) : super(key: key);

  @override
  State<ApiStatusGate> createState() => _ApiStatusGateState();
}

class _ApiStatusGateState extends State<ApiStatusGate> {
  bool _checking = true;
  bool _ok = false;
  static const String _statusUrl = 'https://southeastasiaagriculture.com/api/v1/api_status.php';
  static const String _updateUrl = 'https://southeastasiaagriculture.com/api/v1/app_update.php';

  @override
  void initState() {
    super.initState();
    // Run check after first frame so context is available for dialog/snackbar
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkApi());

    // Configure Firebase Messaging (foreground handlers and permission request)
    _configureFirebaseMessaging();
  }

  void _configureFirebaseMessaging() async {
    try {
      debugPrint('FirebaseMessaging: configuring...');
      // Request permission (iOS)
      final fcm = FirebaseMessaging.instance;
      await fcm.requestPermission(alert: true, badge: true, sound: true);

      // Get token (optional - you can send this to your server)
      final token = await fcm.getToken();
      if (token != null) {
        // Save token to server but don't await indefinitely — fire-and-forget with timeout handled by ApiService
        final platformStr = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');
        ApiService.saveFcmToken(fcmToken: token, platform: platformStr).then((ok) {
          debugPrint('FCM token saved: $ok');
        }).catchError((err) {
          debugPrint('FCM token save error: $err');
        });
      }

      // Listen for token refresh and update server (fire-and-forget)
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        final platformStr = Platform.isAndroid ? 'android' : (Platform.isIOS ? 'ios' : 'unknown');
        ApiService.saveFcmToken(fcmToken: newToken, platform: platformStr).then((ok) {
          debugPrint('FCM refreshed token saved: $ok');
        }).catchError((err) {
          debugPrint('FCM refresh save error: $err');
        });
      });

      // Foreground message handler: show local notification when a message arrives
      FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
        final notification = message.notification;
        if (notification != null) {
          const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
            'default_channel',
            'Default',
            channelDescription: 'General notifications',
            importance: Importance.max,
            priority: Priority.high,
          );
          const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);
          await flutterLocalNotificationsPlugin.show(message.hashCode, notification.title, notification.body, platformDetails);
        }
      });
      debugPrint('FirebaseMessaging: configured');
    } catch (e, st) {
      debugPrint('FirebaseMessaging configuration error: $e');
      debugPrint('$st');
    }
  }

  Future<void> _checkApi() async {
    setState(() {
      _checking = true;
    });

    try {
      final uri = Uri.parse(_statusUrl);
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        setState(() {
          _ok = true;
        });
        return;
      }
    } catch (_) {
      // treat as not ok
    } finally {
      setState(() {
        _checking = false;
      });
    }

    // Not OK -> show blocking dialog prompting update
    await _showUpdateDialog();
  }

  Future<void> _showUpdateDialog() async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Update required'),
          content: const Text('A required update is available. Please update the application to continue.'),
          actions: [
            // TextButton(
            //   onPressed: () {
            //     Navigator.of(ctx).pop();
            //     // Retry
            //     _checkApi();
            //   },
            //   child: const Text('Retry'),
            // ),
            TextButton(
              onPressed: () async {
                final uri = Uri.parse(_updateUrl);
                try {
                  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
                  if (!launched) {
                    await Clipboard.setData(ClipboardData(text: _updateUrl));
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update link copied to clipboard')));
                  }
                } catch (_) {
                  await Clipboard.setData(ClipboardData(text: _updateUrl));
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update link copied to clipboard')));
                }
              },
              child: const Text('Update'),
            ),
            TextButton(
              onPressed: () {
                // Exit app
                SystemNavigator.pop();
              },
              child: const Text('Exit'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_ok) {
      // API ok — proceed to onboarding
      return const OnboardingScreen();
    }

    // If not ok and dialog has been dismissed, show a small retry UI
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Update required', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _checkApi, child: const Text('Retry')),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                final uri = Uri.parse(_updateUrl);
                try {
                  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
                  if (!launched) {
                    await Clipboard.setData(ClipboardData(text: _updateUrl));
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update link copied to clipboard')));
                  }
                } catch (_) {
                  await Clipboard.setData(ClipboardData(text: _updateUrl));
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Update link copied to clipboard')));
                }
              },
              child: const Text('Copy update link'),
            ),
          ],
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
