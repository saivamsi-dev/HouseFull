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
        projectId: 'demo-ludo',
        databaseURL: 'http://127.0.0.1:9000?ns=demo-ludo-default-rtdb',
      )
    : FirebaseOptions(
        apiKey: 'AIzaSyAmF8PDXz5vZmPODqE2CIBVtudBjfeoQzo',
        authDomain: 'ludo-ec2e0.firebaseapp.com',
        databaseURL: 'https://ludo-ec2e0-default-rtdb.firebaseio.com',
        projectId: 'ludo-ec2e0',
        storageBucket: 'ludo-ec2e0.firebasestorage.app',
        messagingSenderId: '780021252895',
        appId: '1:780021252895:web:3cd8dcf285422e6f96262a',
      );
