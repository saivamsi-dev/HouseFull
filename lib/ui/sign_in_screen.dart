import 'package:material_ui/material_ui.dart';

import '../platform/platform.dart' as platform;
import '../services/auth_service.dart';
import '../theme.dart';
import 'common.dart';
import 'install.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.auth, required this.invited});
  final AuthService auth;
  final bool invited;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.auth.signIn();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    children: [
      const Wordmark(),
      const SizedBox(height: 14),
      Text(
        widget.invited ? 'Your friend is waiting. Sign in to join the room.' : 'Live Tambola with your friends. Share a link, mark your numbers, shout HOUSE FULL!',
        textAlign: TextAlign.center,
        style: reading(16, color: cream),
      ),
      const SizedBox(height: 20),
      if (platform.isInAppBrowser)
        Raised(
          child: Text(
            'Google sign-in does not work inside this app. Open the menu and choose "Open in browser", then sign in there.',
            style: reading(16, color: cream),
          ),
        )
      else
        ChunkyButton(
          label: _busy ? 'Opening Google…' : 'Continue with Google',
          onPressed: _busy ? null : _signIn,
        ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(
          _error!,
          textAlign: TextAlign.center,
          style: reading(16, color: cream),
        ),
      ],
      const SizedBox(height: 16),
      Text(
        'Friends see your Google photo and the name you choose.',
        textAlign: TextAlign.center,
        style: reading(14),
      ),
      const InstallCard(),
    ],
  );
}
