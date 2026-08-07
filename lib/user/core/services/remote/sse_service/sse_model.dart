class SseEventModel {
  final String event;
  final String data;
  final String? id;
  final Duration? retry;

  const SseEventModel({required this.event, required this.data, this.id, this.retry});
}