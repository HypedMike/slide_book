import 'package:http/http.dart' as http;

/// Lets a caller abort an in-flight [AiChatProvider.sendMessage] call.
///
/// Providers send a cancellable request through [client], a dedicated
/// [http.Client] that [cancel] closes, which makes the pending request
/// fail. Since not every platform's client aborts the underlying
/// connection on close, callers should also check [isCancelled] after
/// awaiting and throw [AiCancelledException] themselves.
class AiCancellation {
  final http.Client client = http.Client();
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    client.close();
  }

  /// Throws [AiCancelledException] if [cancel] has been called.
  void throwIfCancelled() {
    if (_cancelled) throw const AiCancelledException();
  }
}

/// Thrown when work is interrupted through [AiCancellation.cancel].
class AiCancelledException implements Exception {
  const AiCancelledException();

  @override
  String toString() => 'AiCancelledException';
}
