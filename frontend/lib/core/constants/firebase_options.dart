import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

/// Firebase options generated from google-services.json
/// (project: task1-8964dc6c). Web/iOS use the Android values as fallback;
/// add platform apps in the Firebase console if those targets are used.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBj9cSYSJ3dIi2sMyI8jcSkefX7Uw3qZAA',
    appId: '1:41016173641:android:751386072871eea469cb98',
    messagingSenderId: '41016173641',
    projectId: 'task1-8964dc6c',
    storageBucket: 'task1-8964dc6c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBj9cSYSJ3dIi2sMyI8jcSkefX7Uw3qZAA',
    appId: '1:41016173641:android:751386072871eea469cb98',
    messagingSenderId: '41016173641',
    projectId: 'task1-8964dc6c',
    storageBucket: 'task1-8964dc6c.firebasestorage.app',
  );
}
