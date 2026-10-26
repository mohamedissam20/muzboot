// شرح: هذا الملف مسؤول عن _watch Connectivity داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension WatchConnectivityPart on ChatHandler {
  Future<void> _watchConnectivity() async {
    final connectivity = Connectivity();
    try {
      isNetworkAvailable = _hasNetwork(await connectivity.checkConnectivity());
    } catch (_) {
      // The SSE retry loop still works if the platform connectivity check fails.
    }

    if (cubit.isClosed) return;
    connectivitySubscription = connectivity.onConnectivityChanged.listen((
      results,
    ) {
      final isAvailable = _hasNetwork(results);
      final networkWasRestored = isNetworkAvailable == false && isAvailable;
      isNetworkAvailable = isAvailable;
      if (networkWasRestored) unawaited(_handleNetworkRestored());
    });
  }
}
