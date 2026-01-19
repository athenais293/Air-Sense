import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBdDcENf3kKO7h8J4I9rW7u1xjDg_NBwsg',
    appId: '1:475673075801:web:12337730cc1e15d17dd148',
    messagingSenderId: '475673075801',
    projectId: 'airsense-1fad5',
    authDomain: 'airsense-1fad5.firebaseapp.com',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC_YOUR_ANDROID_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:android:YOUR_APP_ID',
    messagingSenderId: 'YOUR_PROJECT_NUMBER',
    projectId: 'airsense-1fad5',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC_YOUR_IOS_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:ios:YOUR_APP_ID',
    messagingSenderId: 'YOUR_PROJECT_NUMBER',
    projectId: 'airsense-1fad5',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.appspot.com',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyC_YOUR_MACOS_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:macos:YOUR_APP_ID',
    messagingSenderId: 'YOUR_PROJECT_NUMBER',
    projectId: 'airsense-1fad5',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.appspot.com',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC_YOUR_WINDOWS_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:windows:YOUR_APP_ID',
    messagingSenderId: 'YOUR_PROJECT_NUMBER',
    projectId: 'airsense-1fad5',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.appspot.com',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyC_YOUR_LINUX_API_KEY',
    appId: '1:YOUR_PROJECT_NUMBER:linux:YOUR_APP_ID',
    messagingSenderId: 'YOUR_PROJECT_NUMBER',
    projectId: 'airsense-1fad5',
    databaseURL:
        'https://airsense-1fad5-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'airsense-1fad5.appspot.com',
  );
}
