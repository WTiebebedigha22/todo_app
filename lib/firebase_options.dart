import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase options for the Android application registered in google-services.json.
/// Configure other platforms with FlutterFire CLI before targeting them.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase web options have not been configured.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase options are currently configured for Android only. '
          'Run FlutterFire CLI to configure this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAa-A_a9bPvLbyfOQy8HHQON6iWyclBlpQ',
    appId: '1:66161311668:android:4a0ab9de1e6e2c77363ce1',
    messagingSenderId: '66161311668',
    projectId: 'todo-2ac1a',
    storageBucket: 'todo-2ac1a.firebasestorage.app',
  );
}
