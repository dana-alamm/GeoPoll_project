//import 'dart:nativewrappers/_internal/vm/lib/developer.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:developer';
class FirebaseNotificationsServices {
  FirebaseMessaging messages=FirebaseMessaging.instance;
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin=FlutterLocalNotificationsPlugin();

  Future<void> setupInteractmessage(BuildContext context)async{
    RemoteMessage? initialMessage =await messages.getInitialMessage();
    if(initialMessage!=null){
      FirebaseMessaging.onMessageOpenedApp.listen((event){});
    }
  }
  Future<String>getDeviceToken() async{
    String? token=await messages.getToken();
    messages.onTokenRefresh.listen((event){token=event;});
    return token!;
  }

  Future<void>initLocalNotifications()async{
    var androidIntilize=AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettings=InitializationSettings(android: androidIntilize);
    await flutterLocalNotificationsPlugin.initialize( settings: initializationSettings);
  }
  void requestNotificationPermissions()async{
    NotificationSettings settings=await messages.requestPermission(
      alert: true,
      announcement: true,
      badge: true,
      carPlay: true,
      criticalAlert: true,
      provisional: true,
      sound:true,

    );
    if(settings.authorizationStatus == AuthorizationStatus.authorized){
      log('User granted permissions');
    }
      else if(settings.authorizationStatus == AuthorizationStatus.provisional){
      log('User granted  provisional permissions');
    }
    else if(settings.authorizationStatus == AuthorizationStatus.denied){
      log('User denied permissions');
    }
  }
  Future <void> forgroundMessage()async{
    await messages.setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,
    );
    FirebaseMessaging.onMessage.listen((RemoteMessage message){
      if(message.notification!=null){
        _showLocalNotification(message.notification!);

      }
    });
  }
  Future<void> _showLocalNotification(RemoteNotification message) async {
    var androidDetails=AndroidNotificationDetails(
      'channel_id',
      'channel_name',
      channelDescription: 'description',
      importance: Importance.high,
      priority: Priority.high,
      icon:'ic_launcher'
    );
    var platformDetails =NotificationDetails(android: androidDetails);
    await flutterLocalNotificationsPlugin.show(id:0,title:message.title,
    body:message.body,
    notificationDetails: platformDetails);
}
}