part of 'package:shopping/user/core/services/remote/dio_helper.dart';

extension SSEStreamingMethod on DioHelper{
  Future<Either<Failure, Response<ResponseBody>>> stream({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dio.get<ResponseBody>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(
          (options ?? Options()).copyWith(
            responseType: ResponseType.stream,
            receiveTimeout: Duration.zero,
          ),
          accessToken,
        ),
      );
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}

