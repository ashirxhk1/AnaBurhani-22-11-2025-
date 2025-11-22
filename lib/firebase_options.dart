import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyD63LTxMdg4bKkanQRBNps3jaaxjnzyupI',
        appId: '1:169998057982:web:eec8888db708158369c0af',
        messagingSenderId: '169998057982',
        projectId: 'spiritual-guidance-app-f1306',
        authDomain: 'spiritual-guidance-app-f1306.firebaseapp.com',
        storageBucket: 'spiritual-guidance-app-f1306.appspot.com',
      );
    }

    // Android
    return const FirebaseOptions(
      apiKey: 'AIzaSyD63LTxMdg4bKkanQRBNps3jaaxjnzyupI',
      appId: '1:169998057982:android:eec8888db708158369c0af',
      messagingSenderId: '169998057982',
      projectId: 'spiritual-guidance-app-f1306',
      storageBucket: 'spiritual-guidance-app-f1306.appspot.com',
    );
  }
}
