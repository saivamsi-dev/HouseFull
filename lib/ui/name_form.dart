import 'package:material_ui/material_ui.dart';

import '../platform/platform.dart' as platform;
import '../services/player_name.dart';
import '../theme.dart';
import 'common.dart';

/// Asks for the name friends will see. Used once after signing in, and again
/// whenever the player edits it.
class NameForm extends StatefulWidget {
  const NameForm({
    super.key,
    required this.initial,
    required this.button,
    required this.onSave,
  });

  final String initial;
  final String button;
  final Future<void> Function(String name) onSave;

  @override
  State<NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<NameForm> {
  late final _text = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = cleanName(_text.text);
    if (name == null) {
      setState(() => _error = 'Type a name first');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onSave(name);
      platform.playSound('join');
    } on Exception catch (e) {
      debugPrint('HouseFull: $e');
      if (mounted) {
        setState(() => _error = 'Could not save. Check your internet.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Your player name', style: reading(14)),
      const SizedBox(height: 6),
      TextField(
        controller: _text,
        autofocus: true,
        maxLength: maxNameLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        style: display(19),
        decoration: InputDecoration(
          errorText: _error,
          counterStyle: reading(13),
        ),
      ),
      const SizedBox(height: 10),
      ChunkyButton(
        label: _busy ? 'Saving…' : widget.button,
        onPressed: _busy ? null : _save,
      ),
    ],
  );
}

class NameScreen extends StatelessWidget {
  const NameScreen({super.key, required this.initial, required this.onSave});
  final String initial;
  final Future<void> Function(String name) onSave;

  @override
  Widget build(BuildContext context) => PageFrame(
    children: [
      const Wordmark(),
      const SizedBox(height: 16),
      Text(
        'What should friends call you?',
        textAlign: TextAlign.center,
        style: display(21),
      ),
      const SizedBox(height: 16),
      Raised(
        child: NameForm(initial: initial, button: "Let's play", onSave: onSave),
      ),
      const SizedBox(height: 16),
      Text(
        'You can change it any time from the home screen.',
        textAlign: TextAlign.center,
        style: reading(14),
      ),
    ],
  );
}

Future<void> editName(
  BuildContext context, {
  required String current,
  required Future<void> Function(String name) onSave,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Change your name'),
    content: SizedBox(
      width: 340,
      child: NameForm(
        initial: current,
        button: 'Save name',
        onSave: (name) async {
          await onSave(name);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ),
  ),
);
