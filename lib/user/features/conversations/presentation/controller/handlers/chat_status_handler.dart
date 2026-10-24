import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_presence_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/listen_typing_use_case.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/set_typing_use_case.dart';

import '../chat_cubit.dart';

/// مسؤول عن إدارة حالة الاتصال والتواجد الحي للطرف الآخر (Online / Offline / Last Seen)
/// ومؤشر الكتابة التفاعلي (Typing Indicator) للطرفين.
class ChatStatusHandler {
  // فترات الصلاحية الزمنية
  static const Duration presenceFreshness = Duration(seconds: 25);
  static const Duration typingFreshness = Duration(seconds: 5);
  static const Duration typingHeartbeatInterval = Duration(seconds: 2);
  static const Duration typingIdleDelay = Duration(seconds: 2);

  final ChatCubit cubit;
  final ListenPresenceUseCase listenPresenceUseCase;
  final ListenTypingUseCase listenTypingUseCase;
  final SetTypingUseCase setTypingUseCase;

  ChatStatusHandler(
    this.cubit, {
    required this.listenPresenceUseCase,
    required this.listenTypingUseCase,
    required this.setTypingUseCase,
  });

  // رموز الإلغاء للطلبات النشطة
  CancelToken? typingCancelToken;
  CancelToken? presenceCancelToken;
  CancelToken? typingWriteCancelToken;

  // الاشتراكات الحية في تدفق البيانات SSE
  StreamSubscription? typingSubscription;
  StreamSubscription? presenceSubscription;

  // مؤقتات إدارة الكتابة والتواجد
  Timer? typingIdleTimer;
  Timer? typingHeartbeatTimer;
  Timer? typingExpiryTimer;
  Timer? presenceExpiryTimer;

  String? otherUserId;
  int requestId = 0;
  bool isTyping = false;
  bool isTypingWriteInFlight = false;

  String get currentUserId => AppConstants.user?.id ?? '';

  /// بدء الاستماع لتواجد وكتابة الطرف الآخر
  void start({required String conversationId, required String otherUserId}) {
    if (cubit.isClosed) return;

    final currentRequestId = ++requestId;
    this.otherUserId = otherUserId;
    unawaited(listenForTyping(conversationId, currentRequestId));
    unawaited(listenForPresence(otherUserId, currentRequestId));
  }

  /// الاستماع لمؤشر كتابة الطرف الآخر عبر SSE
  Future<void> listenForTyping(String conversationId, int currentRequestId) async {
    final cancelToken = CancelToken();
    typingCancelToken = cancelToken;

    final result = await listenTypingUseCase.call(
      conversationId: conversationId,
      cancelToken: cancelToken,
    );

    if (isStopped(currentRequestId, cancelToken)) return;

    result.fold(
      (_) => setOtherUserTyping(false),
      (stream) {
        typingSubscription = stream.listen(
          (snapshotResult) {
            if (isStopped(currentRequestId, cancelToken)) return;
            snapshotResult.fold(
              (_) => setOtherUserTyping(false),
              (snapshot) {
                final targetUserId = otherUserId;
                if (targetUserId != null) {
                  applyTypingSnapshot(snapshot, targetUserId);
                }
              },
            );
          },
          onError: (Object _, StackTrace __) {
            if (!isStopped(currentRequestId, cancelToken)) {
              setOtherUserTyping(false);
            }
          },
        );
      },
    );
  }

  /// فحص آخر وقت كتابة وتحديث الحالة بناءً على فترة الصلاحية (5 ثوانٍ)
  void applyTypingSnapshot(Map<String, dynamic> snapshot, String userId) {
    final userTyping = snapshot[userId];
    final rawTimestamp = userTyping is Map ? userTyping['lastTypingAt'] : null;
    final lastTypingAt = rawTimestamp is num ? rawTimestamp.toInt() : null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final isStillTyping =
        lastTypingAt != null &&
        now - lastTypingAt <= typingFreshness.inMilliseconds;

    typingExpiryTimer?.cancel();
    if (isStillTyping) {
      // إيقاف مؤشر الكتابة تلقائياً بمجرد انتهاء المهلة
      final expiresIn = lastTypingAt + typingFreshness.inMilliseconds - now + 1;
      typingExpiryTimer = Timer(
        Duration(milliseconds: expiresIn > 0 ? expiresIn : 1),
        () => setOtherUserTyping(false),
      );
    }

    setOtherUserTyping(isStillTyping);
  }

  /// تحديث حالة كتابة الطرف الآخر في الـ State
  void setOtherUserTyping(bool isTypingValue) {
    if (cubit.isClosed || cubit.state.isOtherUserTyping == isTypingValue) return;
    typingExpiryTimer?.cancel();
    cubit.emit(cubit.state.copyWith(isOtherUserTyping: isTypingValue));
  }

  /// الاستماع لتواجد الطرف الآخر عبر SSE
  Future<void> listenForPresence(String userId, int currentRequestId) async {
    final cancelToken = CancelToken();
    presenceCancelToken = cancelToken;

    final result = await listenPresenceUseCase.call(
      userId: userId,
      cancelToken: cancelToken,
    );

    if (isStopped(currentRequestId, cancelToken)) return;

    result.fold(
      (_) => setPresenceDisconnected(),
      (stream) {
        presenceSubscription = stream.listen(
          (snapshotResult) {
            if (isStopped(currentRequestId, cancelToken)) return;
            snapshotResult.fold(
              (_) => setPresenceDisconnected(),
              applyPresenceSnapshot,
            );
          },
          onError: (Object _, StackTrace __) {
            if (!isStopped(currentRequestId, cancelToken)) {
              setPresenceDisconnected();
            }
          },
        );
      },
    );
  }

  /// تحليل لقطة التواجد وتحديث حالة Online و Last Seen
  void applyPresenceSnapshot(Map<String, dynamic> snapshot) {
    final rawLastSeen = snapshot['lastSeen'];
    final lastSeenAt = rawLastSeen is num && rawLastSeen > 0
        ? rawLastSeen.toInt()
        : null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final isOnline =
        lastSeenAt != null &&
        now - lastSeenAt <= presenceFreshness.inMilliseconds;

    presenceExpiryTimer?.cancel();
    if (isOnline) {
      // تحويل المستخدم لـ Offline تلقائياً بعد مرور 25 ثانية دون تجديد
      final expiresIn = lastSeenAt + presenceFreshness.inMilliseconds - now + 1;
      presenceExpiryTimer = Timer(
        Duration(milliseconds: expiresIn > 0 ? expiresIn : 1),
        () {
          if (cubit.isClosed) return;
          cubit.emit(cubit.state.copyWith(isOtherUserOnline: false));
        },
      );
    }

    cubit.emit(
      cubit.state.copyWith(
        isPresenceStreamConnected: true,
        isOtherUserOnline: isOnline,
        otherUserLastSeenAt: lastSeenAt,
        clearOtherUserLastSeenAt: lastSeenAt == null,
      ),
    );
  }

  void setPresenceDisconnected() {
    if (cubit.isClosed) return;
    cubit.emit(cubit.state.copyWith(isPresenceStreamConnected: false));
  }

  /// يُستدعى عند تغيير نص حقل الإدخال لبث إشارة الكتابة
  void updateTyping(String value) {
    if (cubit.isClosed) return;
    typingIdleTimer?.cancel();

    if (value.trim().isEmpty) {
      stopTyping();
      return;
    }

    if (!isTyping) {
      isTyping = true;
      unawaited(writeTypingTimestamp());
      typingHeartbeatTimer = Timer.periodic(
        typingHeartbeatInterval,
        (_) => unawaited(writeTypingTimestamp()),
      );
    }

    typingIdleTimer = Timer(typingIdleDelay, stopTyping);
  }

  /// إيقاف بث نبضات الكتابة
  void stopTyping() {
    typingIdleTimer?.cancel();
    typingHeartbeatTimer?.cancel();
    typingIdleTimer = null;
    typingHeartbeatTimer = null;
    isTyping = false;
  }

  /// إرسال الطابع الزمني الحالي للكتابة إلى السيرفر
  Future<void> writeTypingTimestamp() async {
    final userId = currentUserId;
    final conversationId = cubit.conversationId;
    if (userId.isEmpty || cubit.isClosed || !isTyping || isTypingWriteInFlight) {
      return;
    }

    isTypingWriteInFlight = true;
    try {
      final cancelToken = CancelToken();
      typingWriteCancelToken = cancelToken;
      await setTypingUseCase.call(
        conversationId: conversationId,
        userId: userId,
        cancelToken: cancelToken,
      );
    } catch (_) {
      // النبضة التالية بعد ثانيتين ستعيد المحاولة تلقائياً
    } finally {
      typingWriteCancelToken = null;
      isTypingWriteInFlight = false;
    }
  }

  /// التحقق مما إذا تم إيقاف المعالج أو تغيير الطلب
  bool isStopped(int currentRequestId, CancelToken cancelToken) {
    return cubit.isClosed || cancelToken.isCancelled || currentRequestId != requestId;
  }

  /// إيقاف كل الاشتراكات والمؤقتات وتنظيف الذاكرة
  Future<void> stop() async {
    requestId++;
    otherUserId = null;
    stopTyping();
    typingExpiryTimer?.cancel();
    presenceExpiryTimer?.cancel();
    typingCancelToken?.cancel();
    presenceCancelToken?.cancel();
    typingWriteCancelToken?.cancel();

    final prevTypingSubscription = typingSubscription;
    final prevPresenceSubscription = presenceSubscription;
    typingSubscription = null;
    presenceSubscription = null;
    await prevTypingSubscription?.cancel();
    await prevPresenceSubscription?.cancel();
  }
}
