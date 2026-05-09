import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'В Firebase нет приложения iOS/macOS: добавьте платформу в консоли '
          'или запустите flutterfire configure.',
        );
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Linux не настроен: добавьте платформу через flutterfire configure.',
        );
      default:
        throw UnsupportedError(
          'Платформа не поддержана: $defaultTargetPlatform',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDB_JhngsZ6CdctIc3Hp1GXtDqt0-1Ddtw',
    appId: '1:568759927973:web:cb29445e2f7b698c84b94c',
    messagingSenderId: '568759927973',
    projectId: 'prakt11-2249c',
    authDomain: 'prakt11-2249c.firebaseapp.com',
    storageBucket: 'prakt11-2249c.firebasestorage.app',
    measurementId: 'G-MK54X4DWJ2',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDB_JhngsZ6CdctIc3Hp1GXtDqt0-1Ddtw',
    appId: '1:568759927973:android:5eccd41e3283e88a84b94c',
    messagingSenderId: '568759927973',
    projectId: 'prakt11-2249c',
    storageBucket: 'prakt11-2249c.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDB_JhngsZ6CdctIc3Hp1GXtDqt0-1Ddtw',
    appId: '1:568759927973:web:cb29445e2f7b698c84b94c',
    messagingSenderId: '568759927973',
    projectId: 'prakt11-2249c',
    authDomain: 'prakt11-2249c.firebaseapp.com',
    storageBucket: 'prakt11-2249c.firebasestorage.app',
    measurementId: 'G-MK54X4DWJ2',
  );
}
