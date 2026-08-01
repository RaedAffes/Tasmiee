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
    apiKey: 'AIzaSyBK-dubc_TFmZd-1OIAvN7K7wT1IX_-m04',
    appId: '1:1038529851638:web:de6e64656b6e2e23b63cd7',
    messagingSenderId: '1038529851638',
    projectId: 'tasmiee',
    authDomain: 'tasmiee.firebaseapp.com',
    storageBucket: 'tasmiee.firebasestorage.app',
    measurementId: 'G-QXEHVTB9X3',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAiBw-yo9DNEAs66cU_1JdZwZByN5_mzcE',
    appId: '1:1038529851638:android:df27feade868943db63cd7',
    messagingSenderId: '1038529851638',
    projectId: 'tasmiee',
    storageBucket: 'tasmiee.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBa056yNhDulr_Br-XoNeyUWw6h7CQHA6E',
    appId: '1:1038529851638:ios:10b15463f575fe69b63cd7',
    messagingSenderId: '1038529851638',
    projectId: 'tasmiee',
    storageBucket: 'tasmiee.firebasestorage.app',
    iosClientId: '1038529851638-jgb4du1va41u0gi8lng7ifqet5gjg51c.apps.googleusercontent.com',
    iosBundleId: 'com.tasmi3.tasmi3',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBa056yNhDulr_Br-XoNeyUWw6h7CQHA6E',
    appId: '1:1038529851638:ios:10b15463f575fe69b63cd7',
    messagingSenderId: '1038529851638',
    projectId: 'tasmiee',
    storageBucket: 'tasmiee.firebasestorage.app',
    iosClientId: '1038529851638-jgb4du1va41u0gi8lng7ifqet5gjg51c.apps.googleusercontent.com',
    iosBundleId: 'com.tasmi3.tasmi3',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBK-dubc_TFmZd-1OIAvN7K7wT1IX_-m04',
    appId: '1:1038529851638:web:1ab3ea705ac641b2b63cd7',
    messagingSenderId: '1038529851638',
    projectId: 'tasmiee',
    authDomain: 'tasmiee.firebaseapp.com',
    storageBucket: 'tasmiee.firebasestorage.app',
    measurementId: 'G-SG2CQ2C3PS',
  );
}
