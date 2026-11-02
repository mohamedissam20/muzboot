class VerificationCodeChallenge {
  VerificationCodeChallenge({
    DateTime Function()? now,
    this.lifetime = const Duration(minutes: 5),
    this.maxAttempts = 5,
  }) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Duration lifetime;
  final int maxAttempts;

  String? _code;
  DateTime? _expiresAt;
  int _failedAttempts = 0;

  bool get isActive => _code != null && _expiresAt != null;

  void issue(String code) {
    _code = code;
    _expiresAt = _now().add(lifetime);
    _failedAttempts = 0;
  }

  bool verify(String code) {
    final expectedCode = _code;
    final expiresAt = _expiresAt;
    if (expectedCode == null || expiresAt == null) return false;

    if (!_now().isBefore(expiresAt)) {
      clear();
      return false;
    }

    if (code != expectedCode) {
      _failedAttempts++;
      if (_failedAttempts >= maxAttempts) clear();
      return false;
    }

    clear();
    return true;
  }

  void clear() {
    _code = null;
    _expiresAt = null;
    _failedAttempts = 0;
  }
}
