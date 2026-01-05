// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart';

// class FcmService {
//   static Future<String?> getToken() async {
//     final fcm = FirebaseMessaging.instance;

//     if (kIsWeb) {
//       return await fcm.getToken(
//         vapidKey: "YOUR_WEB_VAPID_KEY_HERE", // 🔑 REQUIRED
//       );
//     } else {
//       return await fcm.getToken();
//     }
//   }
// }
