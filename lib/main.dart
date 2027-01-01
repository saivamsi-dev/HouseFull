import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_config.dart';
import 'platform/platform.dart' as platform;
import 'services/auth_service.dart';
import 'services/player_name.dart';
import 'services/room_code.dart';
import 'services/room_service.dart';
import 'theme.dart';
import 'ui/common.dart';
import 'ui/home_screen.dart';
import 'ui/keyboard_space.dart';
import 'ui/name_form.dart';
import 'ui/room_screen.dart';
import 'ui/sign_in_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final page = Uri.base;
  usePathUrlStrategy();
  await Firebase.initializeApp(options: firebaseOptions);
  final auth = AuthService();
  await auth.prepare(page);
  if (useEmulator) {
    FirebaseDatabase.instance.useDatabaseEmulator('127.0.0.1', 9000);
  }
  platform.onKeyboard((height) => _keyboard.value = height);
  runApp(HouseFullApp(auth: auth, invite: codeFromPath(page.path)));
}

final _keyboard = ValueNotifier(0.0);

class HouseFullApp extends StatelessWidget {
  const HouseFullApp({super.key, required this.auth, this.invite});
  final AuthService auth;
  final String? invite;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HouseFull',
    debugShowCheckedModeBanner: false,
    theme: houseTheme,
    builder: (_, child) => KeyboardSpace(height: _keyboard, child: child!),
    // One screen for every address. The room comes from [invite].
    onGenerateRoute: (_) => _root(),
    onGenerateInitialRoutes: (_) => [_root()],
  );

  Route<void> _root() => MaterialPageRoute(
    builder: (_) => _Shell(auth: auth, invite: invite),
  );
}

class _Shell extends StatefulWidget {
  const _Shell({required this.auth, required this.invite});
  final AuthService auth;
  final String? invite;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  final _rooms = RoomService();
  late String? _code = widget.invite;
  late final StreamSubscription<User?> _sub;
  StreamSubscription<String?>? _nameSub;
  User? _user;
  String? _name;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.auth.changes.listen(_onUser);
  }

  void _onUser(User? user) {
    _nameSub?.cancel();
    setState(() {
      _user = user;
      _name = null;
      _ready = user == null;
    });
    if (user == null) return;
    _nameSub = _rooms
        .name(user.uid)
        .listen(
          (name) => setState(() {
            _name = name;
            _ready = true;
          }),
          onError: (Object e) {
            debugPrint('HouseFull: $e');
            // Playing matters more than the name, so carry on without it.
            setState(() {
              _name = cleanName(user.displayName ?? '') ?? 'Player';
              _ready = true;
            });
          },
        );
  }

  @override
  void dispose() {
    _nameSub?.cancel();
    _sub.cancel();
    super.dispose();
  }

  void _open(String? code) {
    platform.setPath(code == null ? '/' : '/r/$code');
    setState(() => _code = code);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const Loading();
    final user = _user;
    final code = _code;
    if (user == null) {
      return SignInScreen(auth: widget.auth, invited: code != null);
    }
    final name = _name;
    if (name == null) {
      return NameScreen(
        initial: suggestName(user.displayName),
        onSave: (name) => _rooms.setName(user.uid, name),
      );
    }
    if (code != null) {
      return RoomScreen(
        key: ValueKey(code),
        code: code,
        user: user,
        name: name,
        rooms: _rooms,
        onExit: () => _open(null),
      );
    }
    return HomeScreen(
      user: user,
      name: name,
      auth: widget.auth,
      rooms: _rooms,
      onOpenRoom: _open,
    );
  }
}
