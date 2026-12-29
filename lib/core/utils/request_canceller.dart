/// Pure Dart cancellation handle so domain/presentation layers can cancel
/// in-flight requests without importing Dio or HTTP-client types.
class RequestCanceller {
  bool _isCancelled = false;
  String? _reason;
  final List<void Function(String? reason)> _listeners = [];

  bool get isCancelled => _isCancelled;
  String? get reason => _reason;

  void onCancel(void Function(String? reason) listener) {
    if (_isCancelled) {
      listener(_reason);
      return;
    }
    _listeners.add(listener);
  }

  void cancel([String? reason]) {
    if (_isCancelled) return;
    _isCancelled = true;
    _reason = reason;
    for (final listener in List<void Function(String?)>.of(_listeners)) {
      listener(reason);
    }
    _listeners.clear();
  }
}
