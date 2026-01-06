// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';

// class WebPushService {
//   static Future<void> requestPermission() async {
//     if (!kIsWeb) return;

//     final messaging = FirebaseMessaging.instance;

//     final settings = await messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     debugPrint("Web permission: ${settings.authorizationStatus}");
//   }
// }

// class FirebaseMessaging {
//   static get instance => null;
// }
