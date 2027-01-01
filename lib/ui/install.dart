import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/platform.dart' as platform;
import '../theme.dart';
import 'common.dart';

/// Offers installation where the device supports it. Android shows its own
/// prompt. iPhones have none, so they get a step-by-step guide instead.
class InstallCard extends StatefulWidget {
  const InstallCard({super.key});
  @override
  State<InstallCard> createState() => _InstallCardState();
}

class _InstallCardState extends State<InstallCard> {
  late final Timer _check;

  @override
  void initState() {
    super.initState();
    // The browser may offer installation a moment after the page opens.
    _check = Timer.periodic(const Duration(seconds: 2), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _check.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (platform.isInstalled) return const SizedBox.shrink();
    if (!platform.canInstall && !platform.isIos) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Raised(
        child: Row(
          children: [
            Expanded(child: Text('Keep it on your phone', style: display(16))),
            const SizedBox(width: 8),
            ChunkyButton.quiet(
              label: platform.isIos ? 'Add to iPhone' : 'Install',
              icon: Icons.install_mobile_rounded,
              onPressed: platform.isIos
                  ? () => showIphoneGuide(context)
                  : platform.install,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showIphoneGuide(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: curtainDark,
      constraints: const BoxConstraints(maxWidth: 480),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => const IphoneGuide(),
    );

class IphoneGuide extends StatelessWidget {
  const IphoneGuide({super.key, this.inSafari});

  /// Overrides browser detection in tests.
  final bool? inSafari;

  @override
  Widget build(BuildContext context) {
    final safari = inSafari ?? platform.isIosSafari;
    final site = Uri.base.origin;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add HouseFull to your iPhone', style: display(24)),
            const SizedBox(height: 4),
            Text(
              safari
                  ? 'Apple has no install button for websites, but this takes a few seconds.'
                  : 'This works best in Safari. Copy the link, then open it there.',
              style: reading(15),
            ),
            const SizedBox(height: 16),
            if (!safari) ...[
              ChunkyButton(
                label: 'Copy link for Safari',
                icon: Icons.copy_rounded,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: site));
                  if (context.mounted) {
                    showNote(context, 'Copied. Now open Safari and paste it.');
                    Navigator.pop(context);
                  }
                },
              ),
              const SizedBox(height: 14),
              Text('Then, in Safari:', style: display(18)),
              const SizedBox(height: 8),
            ],
            const _Step(
              1,
              Icons.ios_share_rounded,
              'Tap Share',
              'Cannot see it? Tap the three dots (•••) beside the address first.',
            ),
            const _Step(
              2,
              Icons.add_box_outlined,
              'Tap Add to Home Screen',
              'Scroll down the list to find it.',
            ),
            const _Step(
              3,
              Icons.check_circle_outline_rounded,
              'Tap Add',
              'If you see "Open as Web App", leave it on.',
            ),
            const SizedBox(height: 8),
            ChunkyButton.quiet(
              label: 'Got it',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.icon, this.title, this.detail);
  final int number;
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: curtain, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$number. $title', style: display(18)),
              Text(detail, style: reading(14)),
            ],
          ),
        ),
      ],
    ),
  );
}
