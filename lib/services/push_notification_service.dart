// import "package:firebase_messaging/firebase_messaging.dart";
// import "package:flutter_local_notifications/flutter_local_notifications.dart";
// import 'package:flutter/foundation.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// // Handle background messages
// @pragma('vm:entry-point')
// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   print("📩 Background Message: ${message.notification?.title}");
// }

// class PushNotificationService {
//   static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//   static final FlutterLocalNotificationsPlugin _localNotifications =
//       FlutterLocalNotificationsPlugin();

//   static String? _fcmToken;

//   // Initialize push notifications
//   static Future<void> initialize() async {
//     try {
//       // Request permission (iOS/Web)
//       await _requestPermission();

//       // Initialize local notifications (for Android foreground)
//       await _initializeLocalNotifications();

//       // Get FCM token
//       await _getFCMToken();

//       // Handle foreground messages
//       FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

//       // Handle notification taps
//       FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

//       // Handle background messages
//       FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

//       print("✅ Push notifications initialized");
//     } catch (e) {
//       print("❌ Error initializing push notifications: $e");
//     }
//   }

//   // Request notification permission
//   static Future<void> _requestPermission() async {
//     final settings = await _messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//       provisional: false,
//     );

//     print("📱 Notification permission: ${settings.authorizationStatus}");

//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       print("✅ Notifications allowed");
//     } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
//       print("⚠️ Provisional notifications allowed");
//     } else {
//       print("❌ Notifications denied");
//     }
//   }

//   // Initialize local notifications (Android)
//   static Future<void> _initializeLocalNotifications() async {
//     const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
//     const iosSettings = DarwinInitializationSettings(
//       requestAlertPermission: false,
//       requestBadgePermission: false,
//       requestSoundPermission: false,
//     );

//     const settings = InitializationSettings(
//       android: androidSettings,
//       iOS: iosSettings,
//     );

//     await _localNotifications.initialize(
//       settings,
//       onDidReceiveNotificationResponse: (details) {
//         print("📲 Notification tapped: ${details.payload}");
//         // TODO: Navigate to chat screen
//       },
//     );

//     // Create Android notification channel
//     const channel = AndroidNotificationChannel(
//       'chat_messages', // id
//       'Chat Messages', // name
//       description: 'Notifications for new chat messages',
//       importance: Importance.high,
//       enableVibration: true,
//       playSound: true,
//     );

//     await _localNotifications
//         .resolvePlatformSpecificImplementation
//             AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(channel);
//   }

//   // Get FCM token and save to Firestore
//   static Future<void> _getFCMToken() async {
//     try {
//       String? token;

//       if (kIsWeb) {
//         // Web: VAPID key needed (optional)
//         token = await _messaging.getToken(
//           vapidKey: "YOUR_VAPID_KEY", // Get from Firebase Console
//         );
//       } else {
//         // Mobile
//         token = await _messaging.getToken();
//       }

//       if (token != null) {
//         _fcmToken = token;
//         print("🔑 FCM Token: $token");
//         await _saveFCMTokenToFirestore(token);
//       }

//       // Listen for token refresh
//       _messaging.onTokenRefresh.listen(_saveFCMTokenToFirestore);
//     } catch (e) {
//       print("❌ Error getting FCM token: $e");
//     }
//   }

//   // Save FCM token to Firestore
//   static Future<void> _saveFCMTokenToFirestore(String token) async {
//     try {
//       final userId = FirebaseAuth.instance.currentUser?.uid;
//       if (userId == null) return;

//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(userId)
//           .update({
//         'fcmToken': token,
//         'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
//       });

//       print("✅ FCM token saved to Firestore");
//     } catch (e) {
//       print("❌ Error saving FCM token: $e");
//     }
//   }

//   // Handle foreground messages
//   static Future<void> _handleForegroundMessage(RemoteMessage message) async {
//     print("📩 Foreground Message: ${message.notification?.title}");

//     final notification = message.notification;
//     final android = message.notification?.android;

//     if (notification != null) {
//       // Show local notification
//       await _localNotifications.show(
//         notification.hashCode,
//         notification.title,
//         notification.body,
//         NotificationDetails(
//           android: AndroidNotificationDetails(
//             'chat_messages',
//             'Chat Messages',
//             channelDescription: 'Notifications for new chat messages',
//             importance: Importance.high,
//             priority: Priority.high,
//             icon: '@mipmap/ic_launcher',
//             playSound: true,
//             enableVibration: true,
//           ),
//           iOS: const DarwinNotificationDetails(
//             presentAlert: true,
//             presentBadge: true,
//             presentSound: true,
//           ),
//         ),
//         payload: message.data['chatRoomId'],
//       );
//     }
//   }

//   // Handle notification tap
//   static Future<void> _handleNotificationTap(RemoteMessage message) async {
//     print("📲 Notification tapped: ${message.data}");
//     // TODO: Navigate to specific chat
//     final chatRoomId = message.data['chatRoomId'];
//     print("Navigate to chat: $chatRoomId");
//   }

//   // Get FCM token
//   static String? get fcmToken => _fcmToken;

//   // Delete FCM token on logout
//   static Future<void> deleteFCMToken() async {
//     try {
//       final userId = FirebaseAuth.instance.currentUser?.uid;
//       if (userId == null) return;

//       // Remove token from Firestore
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(userId)
//           .update({
//         'fcmToken': FieldValue.delete(),
//       });

//       // Delete token from Firebase
//       await _messaging.deleteToken();

//       print("✅ FCM token deleted");
//     } catch (e) {
//       print("❌ Error deleting FCM token: $e");
//     }
//   }

//   // Send notification to specific user
//   static Future<void> sendNotificationToUser({
//     required String userId,
//     required String title,
//     required String body,
//     Map<String, dynamic>? data,
//   }) async {
//     try {
//       // Get user's FCM token from Firestore
//       final userDoc = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(userId)
//           .get();

//       final fcmToken = userDoc.data()?['fcmToken'];

//       if (fcmToken == null) {
//         print("⚠️ User $userId has no FCM token");
//         return;
//       }

//       // Note: You need to implement a Cloud Function to actually send
//       // the notification. This is just the client-side setup.
//       print("📤 Would send notification to: $fcmToken");
//     } catch (e) {
//       print("❌ Error sending notification: $e");
//     }
//   }
// }










