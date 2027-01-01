import 'package:firebase_auth/firebase_auth.dart';

import '../firebase_config.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  Stream<User?> get changes => _auth.authStateChanges();

  /// With the emulator, `?as=Ravi` signs in a local test player, so several
  /// tabs can be different people.
  Future<void> prepare(Uri page) async {
    if (!useEmulator) return;
    await _auth.useAuthEmulator('127.0.0.1', 9099);
    await _auth.setPersistence(Persistence.NONE);
    final name = page.queryParameters['as'];
    if (name == null) return;
    final email = '${name.toLowerCase()}@test.local';
    const password = 'emulator-only';
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _auth.currentUser!.updateDisplayName(name);
      await _auth.currentUser!.reload();
    }
  }

  /// Returns a message to show, or null when it worked or was cancelled.
  Future<String?> signIn() async {
    try {
      await _auth.signInWithPopup(
        GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'}),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'popup-closed-by-user' || 'cancelled-popup-request' => null,
        'popup-blocked' => 'Your browser blocked the Google window. Allow pop-ups for this site and try again.',
        'unauthorized-domain' =>
          'This web address is not set up for sign-in yet.',
        'network-request-failed' =>
          'No internet connection. Check it and try again.',
        _ => 'Google sign-in did not work. Please try again. (${e.code})',
      };
    }
  }

  Future<void> signOut() => _auth.signOut();
}
