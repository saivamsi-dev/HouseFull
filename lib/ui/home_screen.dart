import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/room_code.dart';
import '../services/room_service.dart';
import '../theme.dart';
import 'common.dart';
import 'install.dart';
import 'name_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.name,
    required this.auth,
    required this.rooms,
    required this.onOpenRoom,
  });

  final User user;
  final String name;
  final AuthService auth;
  final RoomService rooms;
  final ValueChanged<String> onOpenRoom;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _code = TextEditingController();
  late final _record = widget.rooms.record(widget.user.uid);
  Room? _open;
  bool _busy = false;
  String? _codeError;

  @override
  void initState() {
    super.initState();
    unawaited(_findOpenRoom());
  }

  Future<void> _findOpenRoom() async {
    try {
      final room = await widget.rooms.resumable(widget.user.uid);
      if (mounted) setState(() => _open = room);
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<bool> _mayLeaveMatch() async {
    if (!(_open?.isPlaying(widget.user.uid) ?? false)) return true;
    return confirm(
      context,
      title: 'Leave your current show?',
      body: 'The show is still going on. Your seat there is kept.',
      yes: 'Leave it',
      no: 'Stay',
    );
  }

  Future<void> _create() async {
    if (!await _mayLeaveMatch() || !mounted) return;
    setState(() => _busy = true);
    try {
      widget.onOpenRoom(await widget.rooms.create(widget.user, widget.name));
    } on RoomException catch (e) {
      if (mounted) showNote(context, e.message);
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
      if (mounted) {
        showNote(context, 'Could not create a room. Check your internet.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final code = normalizeCode(_code.text);
    if (code == null) {
      setState(() => _codeError = 'Enter the 6-letter code from your friend');
      return;
    }
    if (code != _open?.code && !await _mayLeaveMatch()) return;
    widget.onOpenRoom(code);
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    return PageFrame(
      children: [
        const Wordmark(),
        const SizedBox(height: 16),
        _profile(),
        const SizedBox(height: 16),
        if (open != null) ...[
          ChunkyButton(
            label: open.inLobby
                ? 'Back to room ${open.code}'
                : 'Back to the show',
            icon: Icons.play_arrow_rounded,
            onPressed: () => widget.onOpenRoom(open.code),
          ),
          const SizedBox(height: 10),
          ChunkyButton.quiet(
            label: _busy ? 'Creating…' : 'Create new room',
            icon: Icons.add_rounded,
            onPressed: _busy ? null : _create,
          ),
        ] else
          ChunkyButton(
            label: _busy ? 'Creating…' : 'Create room',
            icon: Icons.add_rounded,
            onPressed: _busy ? null : _create,
          ),
        const SizedBox(height: 14),
        _joinCard(),
        const InstallCard(),
        const SizedBox(height: 6),
        Center(
          child: TextButton(
            onPressed: widget.auth.signOut,
            child: const Text('Sign out'),
          ),
        ),
      ],
    );
  }

  Widget _profile() => Raised(
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(color: bulb, shape: BoxShape.circle),
          child: Avatar(
            name: widget.name,
            photo: widget.user.photoURL ?? '',
            size: 44,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.name,
                overflow: TextOverflow.ellipsis,
                style: display(19),
              ),
              StreamBuilder(
                stream: _record,
                builder: (context, s) => Text(
                  s.hasData
                      ? '${s.data!.points} points, ${s.data!.houses} House Full${s.data!.houses == 1 ? '' : 's'}'
                      : ' ',
                  style: reading(15),
                ),
              ),
            ],
          ),
        ),
        RoundButton(
          icon: Icons.edit_rounded,
          label: 'Change your name',
          color: curtainDark,
          onPressed: () => editName(
            context,
            current: widget.name,
            onSave: (name) => widget.rooms.setName(widget.user.uid, name),
          ),
        ),
      ],
    ),
  );

  Widget _joinCard() => Raised(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Have a room code?', style: display(16)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                onSubmitted: (_) => _join(),
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
                style: display(19).copyWith(letterSpacing: 3),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  hintText: 'K7M2QX',
                  hintStyle: display(
                    19,
                    color: soft.withValues(alpha: 0.5),
                  ).copyWith(letterSpacing: 3),
                  errorText: _codeError,
                  errorMaxLines: 2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ChunkyButton.quiet(label: 'Join', onPressed: _join),
          ],
        ),
      ],
    ),
  );
}
