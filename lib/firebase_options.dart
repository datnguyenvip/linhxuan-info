import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions chưa được cấu hình cho Web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions không hỗ trợ nền tảng $defaultTargetPlatform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAs8ZGnOtQEfCpe7p2H47thwXmHWOVIJLs',
    appId: '1:611879765918:android:5959634de0cd6a9e4af88f',
    messagingSenderId: '611879765918',
    projectId: 'linh-xuan-smart-map',
    storageBucket: 'linh-xuan-smart-map.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCV-bwzp-TzOfFM1Pdq4bJWCSzPZex9lhQ',
    appId: '1:611879765918:ios:44836ff764ed7b294af88f',
    messagingSenderId: '611879765918',
    projectId: 'linh-xuan-smart-map',
    storageBucket: 'linh-xuan-smart-map.firebasestorage.app',
    iosBundleId: 'vn.dodacdat.linhxuansmartmap',
  );
}
