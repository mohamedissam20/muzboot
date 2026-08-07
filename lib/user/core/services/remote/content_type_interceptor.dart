import 'package:dio/dio.dart';

class ContentTypeInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final bool hasBody = options.data != null && !(options.data is String && (options.data as String).isEmpty);

    if (hasBody) {
      final bool? hasContentType = _hasContentType(options);

      if (hasContentType == null || !hasContentType) {
        options.headers['Content-Type'] = 'application/json';
      }
    }

    handler.next(options);
  }

  bool? _hasContentType(RequestOptions options) {
    final List<String> contentTypeStrings = [
      "Content-Type",
      "content-type",
      "CONTENT-TYPE",
      "Content-type",
      "content-Type",
      "CONTENT-type",
      "Content-TYPE",
      "content-TYPE",
      "Content-Type",
      "content-type",
      "CONTENT-TYPE",
      "Content-type",
      "content-Type",
      "CONTENT-type",
      "Content-TYPE",
      "content-TYPE",
      "Content-Type",
      "content-type",
      "CONTENT-TYPE",
      "Content-type",
      "content-Type",
      "CONTENT-type",
      "Content-TYPE",
      "content-TYPE",
      "Content-Type",
      "content-type",
      "CONTENT-TYPE",
      "Content-type",
      "content-Type",
    ];
    final contentType = options.headers[contentTypeStrings.firstWhere((key) => options.headers.containsKey(key), orElse: () => "")];
    if (contentType != null && contentType is String) {
      return contentType.isNotEmpty;
    }
    return null;
  }
}
