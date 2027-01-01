import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/game_controller.dart';
import '../services/room_service.dart';
import '../theme.dart';
import 'common.dart';

const emojis = ['😂', '😎', '😡', '😭', '👏', '❤️'];

const quickMessages = [
  'Hello andi! 👋',
  'Inka okkate kavali! 😱',
  'Na number eppudu? 😭',
  'Konchem slow ga! ✋',
  'Abbo, lucky fellow! 😲',
  'House Full naade! 😎',
  'Bogey bogey! 😂',
  'Nidra vastondi 😴',
  'Super andi! 👏',
  'Chai break? ☕',
  'Malli aadudama? 🎟️',
];

/// The conversation of a room, with ready messages and a box to type in.
class ChatPanel extends StatefulWidget {
  const ChatPanel({
    super.key,
    required this.game,
    required this.onSend,
    required this.onClose,
  });

  final GameController game;
  final ValueChanged<String> onSend;
  final VoidCallback onClose;

  @override
  State<ChatPanel> createState() => _ChatPanelState();
}

class _ChatPanelState extends State<ChatPanel> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// One tap sends it and closes the chat.
  void _quick(String text) {
    widget.onSend(text);
    widget.onClose();
  }

  void _typed() {
    final text = _text.text.trim();
    if (text.isNotEmpty) widget.onSend(text);
    _text.clear();
    if (!_focus.hasFocus) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    // Typing on a phone leaves little room, so only the conversation stays.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Material(
      color: board,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Chat', style: display(21))),
                RoundButton(
                  icon: Icons.close_rounded,
                  label: 'Close chat',
                  onPressed: widget.onClose,
                ),
              ],
            ),
            Expanded(child: _conversation()),
            if (!typing) ...[
              Row(
                children: [
                  for (final e in emojis)
                    Expanded(
                      child: TextButton(
                        onPressed: () => _quick(e),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 48),
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                ],
              ),
              SizedBox(
                height: 138,
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [for (final m in quickMessages) _ready(m)],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            // The send button counts as part of the box, so it stays open.
            TextFieldTapRegion(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      focusNode: _focus,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(maxMessage),
                      ],
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      // Sending must not close and reopen the keyboard.
                      onEditingComplete: _typed,
                      style: reading(16, color: cream),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        hintStyle: reading(16),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  RoundButton(
                    icon: Icons.send_rounded,
                    label: 'Send message',
                    onPressed: _typed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ready(String text) => TextButton(
    onPressed: () => _quick(text),
    style: TextButton.styleFrom(
      backgroundColor: curtainDark,
      foregroundColor: cream,
      minimumSize: const Size(44, 42),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: reading(15),
    ),
    child: Text(text),
  );

  Widget _conversation() {
    final chat = widget.game.room!.chat;
    if (chat.isEmpty) {
      return Center(
        child: Text('Say something to your friends', style: reading(15)),
      );
    }
    return ListView.builder(
      reverse: true,
      itemCount: chat.length,
      itemBuilder: (_, i) => _line(chat[chat.length - 1 - i]),
    );
  }

  Widget _line(Message m) {
    final match = widget.game;
    final p = match.room!.players.where((p) => p.slot == m.slot).firstOrNull;
    final mine = p?.uid == match.uid;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: mine ? teal : curtainDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Text(
                p?.name ?? 'A player',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: display(13, color: bulb),
              ),
            Text(
              m.text,
              style: reading(
                emojis.contains(m.text) ? 28 : 15,
                color: cream,
              ).copyWith(height: 1.25),
            ),
          ],
        ),
      ),
    );
  }
}
