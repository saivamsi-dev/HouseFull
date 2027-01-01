import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:housefull/services/one_at_a_time.dart';

void main() {
  test(
    'a claim waits for the number being saved, even if that fails',
    () async {
      final queue = OneAtATime();
      final saving = Completer<void>();
      final done = <String>[];
      final number = queue.run(() => saving.future);
      final claim = queue.run(() async {
        done.add('claim');
        return 'won';
      });
      await pumpEventQueue();
      expect(done, isEmpty);
      final failed = expectLater(number, throwsStateError);
      saving.completeError(StateError('refused'));
      await failed;
      expect(await claim, 'won');
    },
  );
}
