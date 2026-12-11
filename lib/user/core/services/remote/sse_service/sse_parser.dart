import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

class SseEventModel {
  final String event;
  final String data;
  final String? id;
  final Duration? retry;

  const SseEventModel({
    required this.event,
    required this.data,
    this.id,
    this.retry,
  });
}

abstract final class SseParser {
  static Stream<SseEventModel> parse(
    Stream<Uint8List> stream, {
    void Function(Duration retry)? onRetry,
  }) {
    return stream
        .map<List<int>>((Uint8List bytes) => bytes)
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .transform(SseTransformer(onRetry: onRetry));
  }
}

class SseTransformer extends StreamTransformerBase<String, SseEventModel> {
  final void Function(Duration retry)? onRetry;

  SseTransformer({this.onRetry});

  @override
  Stream<SseEventModel> bind(Stream<String> stream) async* {
    String? event;
    String? lastEventId;
    Duration? retry;
    final List<String> dataLines = <String>[];
    bool isFirstLine = true;

    await for (final String rawLine in stream) {
      String line = rawLine;
      if (isFirstLine) {
        isFirstLine = false;
        if (line.startsWith('\uFEFF')) line = line.substring(1);
      }

      if (line.isEmpty) {
        if (dataLines.isNotEmpty) {
          yield SseEventModel(
            event: event ?? 'message',
            data: dataLines.join('\n'),
            id: lastEventId,
            retry: retry,
          );
        }

        event = null;
        dataLines.clear();
        continue;
      }

      if (line.startsWith(':')) continue;

      final int separatorIndex = line.indexOf(':');
      final String field = separatorIndex < 0
          ? line
          : line.substring(0, separatorIndex);
      String value = separatorIndex < 0
          ? ''
          : line.substring(separatorIndex + 1);

      if (value.startsWith(' ')) value = value.substring(1);

      switch (field) {
        case 'event':
          event = value;
          break;
        case 'data':
          dataLines.add(value);
          break;
        case 'id':
          if (!value.contains('\u0000')) lastEventId = value;
          break;
        case 'retry':
          final bool isDigitsOnly =
              value.isNotEmpty &&
              value.codeUnits.every(
                (int codeUnit) => codeUnit >= 0x30 && codeUnit <= 0x39,
              );
          if (isDigitsOnly) {
            final int? milliseconds = int.tryParse(value);
            if (milliseconds != null) {
              final Duration retryDelay = Duration(milliseconds: milliseconds);
              retry = retryDelay;
              onRetry?.call(retryDelay);
            }
          }
          break;
      }
    }

    if (dataLines.isNotEmpty) {
      yield SseEventModel(
        event: event ?? 'message',
        data: dataLines.join('\n'),
        id: lastEventId,
        retry: retry,
      );
    }
  }
}
