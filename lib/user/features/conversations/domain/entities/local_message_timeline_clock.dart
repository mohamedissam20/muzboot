/// Produces increasing device-local timestamps for one conversation timeline.
class LocalMessageTimelineClock {
  int? _lastTimestamp;

  int next({required DateTime now, Iterable<int> lowerBounds = const []}) {
    var latest = _lastTimestamp ?? 0;
    for (final timestamp in lowerBounds) {
      if (timestamp > latest) latest = timestamp;
    }

    final nowMs = now.millisecondsSinceEpoch;
    final nextTimestamp = nowMs > latest ? nowMs : latest + 1;
    _lastTimestamp = nextTimestamp;
    return nextTimestamp;
  }
}
