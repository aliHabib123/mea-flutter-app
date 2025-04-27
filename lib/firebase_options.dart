// File generated based on GoogleService-Info.plist
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can create these using the Firebase console.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can create these using the Firebase console.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can create these using the Firebase console.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can create these using the Firebase console.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDGw1mr2HyMu734y4fBreKM-4kUIyEEbZc',
    appId: '1:457394411172:android:398a7141565879a78af831',
    messagingSenderId: '457394411172',
    projectId: 'mea-crew',
    storageBucket: 'mea-crew.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCumEfkpWY5S02ouWRP-U56g6DFpK_pMFg',
    appId: '1:457394411172:ios:4ef325d75d673deb8af831',
    messagingSenderId: '457394411172',
    projectId: 'mea-crew',
    storageBucket: 'mea-crew.firebasestorage.app',
    iosClientId: '457394411172-0000000000000000000000.apps.googleusercontent.com', // This is a placeholder, replace with actual value if available
    databaseURL: '', // Add if available
  );
}
