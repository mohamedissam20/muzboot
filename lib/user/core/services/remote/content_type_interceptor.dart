import 'package:dio/dio.dart';

class ContentTypeInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final bool hasBody =
        options.data != null &&
        !(options.data is String && (options.data as String).isEmpty);

    final bool hasContentType = options.headers.keys.any(
      (String name) => name.toLowerCase() == 'content-type',
    );

    if (hasBody && !hasContentType) {
      options.headers['Content-Type'] = 'application/json';
    }

    handler.next(options);
  }
}
