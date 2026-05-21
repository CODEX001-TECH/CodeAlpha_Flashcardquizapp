import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
/// 
/// We generated this manually based on your google-services.json 
/// so you don't need to install the flutterfire CLI right now!
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBCf1nFihiQhuS0fGsGo9n-OYH1u_BtRss',
    appId: '1:103564299137:web:51d5e3af83b14a2de8f680',
    messagingSenderId: '103564299137',
    projectId: 'flash-card-quia-app',
    storageBucket: 'flash-card-quia-app.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBCf1nFihiQhuS0fGsGo9n-OYH1u_BtRss',
    appId: '1:103564299137:android:51d5e3af83b14a2de8f680',
    messagingSenderId: '103564299137',
    projectId: 'flash-card-quia-app',
    storageBucket: 'flash-card-quia-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBCf1nFihiQhuS0fGsGo9n-OYH1u_BtRss',
    appId: '1:103564299137:ios:51d5e3af83b14a2de8f680',
    messagingSenderId: '103564299137',
    projectId: 'flash-card-quia-app',
    storageBucket: 'flash-card-quia-app.firebasestorage.app',
  );
}
