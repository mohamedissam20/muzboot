// شرح: هذه نقطة دخول بدء المحادثة. تنسق الخطوات بالترتيب: إلغاء الجلسة السابقة، تجهيز الحالة، حل هوية الطرف الآخر، تحميل البيانات، ثم فتح الاستريمات.
// كل خطوة مفصلة في ملف مستقل داخل هذا المجلد؛ هذا الملف يوضح تسلسل العمل فقط.
part of '../../chat_handler.dart';

extension StartPart on ChatHandler {
  Future<void> start() async {
    if (cubit.isClosed) return;
    final requestId = ++startRequestId;
    await cancelActiveWork();
    if (!_isStartRequestCurrent(requestId)) return;

    final userId = currentUserId;
    if (userId.isEmpty) {
      _failStartWithoutUser();
      return;
    }

    _resetStartState();
    _showStartLoading();
    final partnerId = await _resolveStartPartner(userId, requestId);
    if (partnerId == null) return;

    cubit.emit(cubit.state.copyWith(otherUserId: partnerId));
    if (!await _clearStartUnreadCount(userId, requestId)) return;
    _startPresenceAndTyping(partnerId);

    final loadToken = _createStartLoadToken();
    final pendingFailure = await loadPendingMessages();
    if (pendingFailure != null)
      showToast(text: pendingFailure, state: ToastStates.error);
    if (!_isStartRequestCurrent(requestId, loadToken)) return;

    if (!await _loadInitialStartPages(userId, partnerId, requestId, loadToken))
      return;
    await _connectStartStreams(userId, partnerId, requestId);
  }
}
