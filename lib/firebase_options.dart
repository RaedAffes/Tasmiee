import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      default:
        return web;
    }
  }

  // TODO: Run `flutterfire configure` to replace these placeholder values

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDQM59E9mY1Vl3K2JlT8HRYig1On4Ep8Ds',
    appId: '1:468956730339:web:7283ed500158f605ebc6d6',
    messagingSenderId: '468956730339',
    projectId: 'tasmieebnet',
    authDomain: 'tasmieebnet.firebaseapp.com',
    storageBucket: 'tasmieebnet.firebasestorage.app',
    measurementId: 'G-BP54E3PYQW',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCiV5-zBZnsjGyStrslCT8QT97IVUhcvQc',
    appId: '1:468956730339:android:d5597a979066111aebc6d6',
    messagingSenderId: '468956730339',
    projectId: 'tasmieebnet',
    storageBucket: 'tasmieebnet.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB6Ap2JHh78VJVZASD3WZfAuJbZLt1MghI',
    appId: '1:468956730339:ios:ddc8d2751ae1bfedebc6d6',
    messagingSenderId: '468956730339',
    projectId: 'tasmieebnet',
    storageBucket: 'tasmieebnet.firebasestorage.app',
    iosClientId: '468956730339-u8nfp1f52l6c5cc40rohv1pa4mpalvu9.apps.googleusercontent.com',
    iosBundleId: 'com.tasmi3.tasmi3',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyB6Ap2JHh78VJVZASD3WZfAuJbZLt1MghI',
    appId: '1:468956730339:ios:ddc8d2751ae1bfedebc6d6',
    messagingSenderId: '468956730339',
    projectId: 'tasmieebnet',
    storageBucket: 'tasmieebnet.firebasestorage.app',
    iosClientId: '468956730339-u8nfp1f52l6c5cc40rohv1pa4mpalvu9.apps.googleusercontent.com',
    iosBundleId: 'com.tasmi3.tasmi3',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDQM59E9mY1Vl3K2JlT8HRYig1On4Ep8Ds',
    appId: '1:468956730339:web:21e38adaea41ff69ebc6d6',
    messagingSenderId: '468956730339',
    projectId: 'tasmieebnet',
    authDomain: 'tasmieebnet.firebaseapp.com',
    storageBucket: 'tasmieebnet.firebasestorage.app',
    measurementId: 'G-240PTT17C2',
  );
}
