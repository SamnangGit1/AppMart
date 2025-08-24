import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyA7fLzqxO9ez4F7hgIjX0mAs-jQmmsD9Mc',
    appId: '1:183278227764:android:bdd749e77082b2751b5561',
    messagingSenderId: '183278227764',
    projectId: 'test-41463c70',
    authDomain: 'test-41463c70.firebaseapp.com',
    databaseURL: 'https://test-41463c70-default-rtdb.firebaseio.com',
    storageBucket: 'test-41463c70.firebasestorage.app',
    measurementId: 'G-TEST12345', // optional, can leave as placeholder
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA7fLzqxO9ez4F7hgIjX0mAs-jQmmsD9Mc',
    appId: '1:183278227764:android:bdd749e77082b2751b5561',
    messagingSenderId: '183278227764',
    projectId: 'test-41463c70',
    databaseURL: 'https://test-41463c70-default-rtdb.firebaseio.com',
    storageBucket: 'test-41463c70.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA7fLzqxO9ez4F7hgIjX0mAs-jQmmsD9Mc',
    appId: '1:183278227764:android:bdd749e77082b2751b5561',
    messagingSenderId: '183278227764',
    projectId: 'test-41463c70',
    databaseURL: 'https://test-41463c70-default-rtdb.firebaseio.com',
    storageBucket: 'test-41463c70.firebasestorage.app',
    iosBundleId: 'com.example.uiassignment1',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA7fLzqxO9ez4F7hgIjX0mAs-jQmmsD9Mc',
    appId: '1:183278227764:android:bdd749e77082b2751b5561',
    messagingSenderId: '183278227764',
    projectId: 'test-41463c70',
    databaseURL: 'https://test-41463c70-default-rtdb.firebaseio.com',
    storageBucket: 'test-41463c70.firebasestorage.app',
    iosBundleId: 'com.example.uiassignment1',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA7fLzqxO9ez4F7hgIjX0mAs-jQmmsD9Mc',
    appId: '1:183278227764:android:bdd749e77082b2751b5561',
    messagingSenderId: '183278227764',
    projectId: 'test-41463c70',
    databaseURL: 'https://test-41463c70-default-rtdb.firebaseio.com',
    storageBucket: 'test-41463c70.firebasestorage.app',
  );
}
