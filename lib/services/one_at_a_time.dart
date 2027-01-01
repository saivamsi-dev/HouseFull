/// Runs jobs in order, each one after the one before it has finished.
class OneAtATime {
  Future<void> _last = Future.value();

  Future<T> run<T>(Future<T> Function() job) {
    final result = _last.then((_) => job());
    // A failed job must not stop the next one.
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }
}
