// شرح: إظهار اكتمال تحميل الصفحة القديمة، وتحديث عدد الرسائل الظاهرة وإظهار فشل أي طلب.
// وظيفة فرعية صغيرة من loadOlderMessages لتسهيل متابعة التنفيذ.
part of '../../chat_handler.dart';

extension FinishOlderPageLoadPart on ChatHandler {
  void _finishOlderPageLoad(String? failureMessage) {
    visibleCount += ChatHandler.pageSize;
    emitMessages(
      isLoadingOlder: false,
      loadingState: failureMessage == null
          ? null
          : FailureLoading(failureMessage),
    );
    if (failureMessage != null)
      showToast(text: failureMessage, state: ToastStates.error);
  }
}
