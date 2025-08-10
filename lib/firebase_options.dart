import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions не поддерживаются для этой платформы.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
      apiKey: "AIzaSyDh58QdIbsbEHiVhu8HZzw80UDEJM1QH8c",
      authDomain: "swipe-23679.firebaseapp.com",
      databaseURL: "https://swipe-23679-default-rtdb.firebaseio.com",
      projectId: "swipe-23679",
      storageBucket: "swipe-23679.firebasestorage.app",
      messagingSenderId: "897368931227",
      appId: "1:897368931227:web:f8c5ebebd1e6b38cd8bf3e",
      measurementId: "G-NYPD2PEVCZ");

  static const FirebaseOptions android = FirebaseOptions(
      apiKey: 'AIzaSyAYPmUyz3J_AJH_F0CgTW9fYVe4IQh_2J8',
      appId: '1:897368931227:android:d62ae664565e0020d8bf3e',
      messagingSenderId: '897368931227',
      projectId: 'swipe-23679',
      storageBucket: 'swipe-23679.firebasestorage.app');
}
