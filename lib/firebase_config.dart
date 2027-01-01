import 'package:firebase_core/firebase_core.dart';

/// Run with `--dart-define=EMULATOR=true` to use the local Firebase emulators.
const useEmulator = bool.fromEnvironment('EMULATOR');

/// These values identify the project and are public in any Firebase website.
/// Access is controlled by `database.rules.json`.
const firebaseOptions = useEmulator
    ? FirebaseOptions(
        apiKey: 'demo',
        appId: 'demo',
        messagingSenderId: 'demo',
        projectId: 'demo-housefull',
        databaseURL: 'http://127.0.0.1:9000?ns=demo-housefull-default-rtdb',
      )
    : FirebaseOptions(
        apiKey: 'AIzaSyB5whJ62oSo2Xgcrp8-8unfEjcTw8sYeT0',
        authDomain: 'housefull-tambola.firebaseapp.com',
        databaseURL: 'https://housefull-tambola-default-rtdb.asia-southeast1.firebasedatabase.app',
        projectId: 'housefull-tambola',
        storageBucket: 'housefull-tambola.firebasestorage.app',
        messagingSenderId: '534595782807',
        appId: '1:534595782807:web:af6f3d1e7c103662d581d2',
      );
