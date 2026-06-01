/// In-memory deduplication by Svix message id (`svix-id`).
class WebhookIdempotencyCache {
  WebhookIdempotencyCache({this.maxEntries = 10000});

  final int maxEntries;
  final _seen = <String>{};
  final _order = <String>[];

  bool seen(String svixId) => _seen.contains(svixId);

  void mark(String svixId) {
    if (_seen.contains(svixId)) return;
    _seen.add(svixId);
    _order.add(svixId);
    while (_order.length > maxEntries) {
      final oldest = _order.removeAt(0);
      _seen.remove(oldest);
    }
  }
}
