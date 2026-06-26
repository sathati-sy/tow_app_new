import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('FirebaseOptions not configured.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCFRufI0f1tzhQF_J176h0d2Xqm2bCYQs4',
    appId: '1:651288618681:android:77f9f3247eb3b494b49d68',
    messagingSenderId: '651288618681',
    projectId: 'sahtati-82a35',
    storageBucket: 'sahtati-82a35.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD1kmI9wHTn5qJmqMXPzEzui19fwZiBLH0',
    appId: '1:651288618681:ios:efc043d332802877b49d68',
    messagingSenderId: '651288618681',
    projectId: 'sahtati-82a35',
    storageBucket: 'sahtati-82a35.firebasestorage.app',
    iosBundleId: 'com.example.towApp',
  );
}
