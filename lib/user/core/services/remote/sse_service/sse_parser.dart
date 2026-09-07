import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

class SseEventModel {
  final String event;
  final String data;
  final String? id;
  final Duration? retry;

  const SseEventModel({required this.event, required this.data, this.id, this.retry});
}

abstract final class SseParser {
  static Stream<SseEventModel> parse(Stream<Uint8List> stream) {
    return stream.map<List<int>>((bytes) => bytes).transform(utf8.decoder).transform(const LineSplitter()).transform(_SseTransformer());
  }
}

class _SseTransformer extends StreamTransformerBase<String, SseEventModel> {
  @override
  Stream<SseEventModel> bind(Stream<String> stream) async* {
    String? event;
    String? id;
    Duration? retry;
    final dataLines = <String>[];

    await for (final line in stream) {
      // Empty line => dispatch event
      if (line.isEmpty) {
        if (dataLines.isNotEmpty) {
          yield SseEventModel(event: event ?? 'message', data: dataLines.join('\n'), id: id, retry: retry);
        }

        event = null;
        id = null;
        retry = null;
        dataLines.clear();

        continue;
      }

      // Comment
      if (line.startsWith(':')) {
        continue;
      }

      final separatorIndex = line.indexOf(':');

      if (separatorIndex == -1) {
        continue;
      }

      final field = line.substring(0, separatorIndex);

      var value = line.substring(separatorIndex + 1);

      if (value.startsWith(' ')) {
        value = value.substring(1);
      }

      switch (field) {
        case 'event':
          event = value;
          break;

        case 'data':
          dataLines.add(value);
          break;

        case 'id':
          id = value;
          break;

        case 'retry':
          final milliseconds = int.tryParse(value);

          if (milliseconds != null) {
            retry = Duration(milliseconds: milliseconds);
          }

          break;
      }
    }

    // لو السيرفر قفل الاتصال بدون إرسال سطر فارغ
    if (dataLines.isNotEmpty) {
      yield SseEventModel(event: event ?? 'message', data: dataLines.join('\n'), id: id, retry: retry);
    }
  }
}
