import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/reset_password/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/reset_password/domain/repository_abstraction/reset_password_repository_abstraction.dart';

class RecordingResetPasswordHttpClientAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  Object? responseData = <String, Object?>{
    'email': 'person@example.test',
    'requestType': 'PASSWORD_RESET',
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(responseData),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeResetPasswordRemoteDataSource extends RemoteDataSourceAbstraction {
  final List<Map<String, dynamic>> requests = <Map<String, dynamic>>[];
  final List<CancelToken> cancelTokens = <CancelToken>[];
  Object? responseData = <String, Object?>{
    'email': 'person@example.test',
    'requestType': 'PASSWORD_RESET',
  };
  Failure? failure;

  @override
  Future<Either<Failure, Response>> sendResetPasswordEmail({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    requests.add(data);
    cancelTokens.add(cancelToken);
    if (failure != null) return Left(failure!);

    return Right(
      Response(
        requestOptions: RequestOptions(path: '/reset-password'),
        data: responseData,
      ),
    );
  }
}

class FakeResetPasswordRepository
    implements ResetPasswordRepositoryAbstraction {
  final List<String> sentEmails = <String>[];
  final List<CancelToken> cancelTokens = <CancelToken>[];
  final List<Either<Failure, Unit>> results = <Either<Failure, Unit>>[];
  Completer<Either<Failure, Unit>>? pendingResult;

  @override
  Future<Either<Failure, Unit>> sendResetPasswordEmail({
    required String email,
    required CancelToken cancelToken,
  }) {
    sentEmails.add(email);
    cancelTokens.add(cancelToken);

    final Completer<Either<Failure, Unit>>? currentPendingResult =
        pendingResult;
    if (currentPendingResult != null) return currentPendingResult.future;

    final Either<Failure, Unit> result = results.isEmpty
        ? const Right(unit)
        : results.removeAt(0);
    return Future<Either<Failure, Unit>>.value(result);
  }
}
