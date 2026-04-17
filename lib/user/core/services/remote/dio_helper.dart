import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shopping/shared/app_constants.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'dart:io';

import 'package:mime/mime.dart';
import 'package:shopping/shared/failures/failures.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/features/item/data/models/product_models/product_model.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

import 'server_end_points.dart';
import '../../../../shared/failures/unknown_failure.dart';
import 'dart:convert';
import 'dart:typed_data' as typed_data;
import 'dart:math';

/// A robust wrapper around [Dio] that centralizes error handling,
/// token injection, and response mapping across the entire application.

abstract class AccessTokenType {}

class UserAccessToken extends AccessTokenType {}

class SpecialAccessToken extends AccessTokenType {
  final String token;
  SpecialAccessToken(this.token);
}

class NoAccessToken extends AccessTokenType {}

class DioHelper {
  final Dio dio;

  const DioHelper({required this.dio});

  /// Performs a GET request.
  Future<Either<Failure, Response<T>>> get<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a POST request.
  Future<Either<Failure, Response<T>>> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a PUT request.
  Future<Either<Failure, Response<T>>> put<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a PATCH request.
  Future<Either<Failure, Response<T>>> patch<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Performs a DELETE request.
  Future<Either<Failure, Response<T>>> delete<T>({
    required String url,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _request<T>(
      () => dio.delete<T>(
        url,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Downloads a file to the system.
  Future<Either<Failure, Response>> download({
    required String url,
    required dynamic savePath,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final response = await dio.download(
        url,
        savePath,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
        onReceiveProgress:
            onReceiveProgress ??
            (received, total) {
              if (kDebugMode && total > 0) {
                if (kDebugMode) {
                  print(
                    "Downloading: ${(received / total * 100).toStringAsFixed(0)}%",
                  );
                }
              }
            },
      );
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  /// Safely merges standard [Options] with the Authorization header
  /// if an access token is provided.
  Options? _mergeOptions(Options? options, AccessTokenType accessToken) {
    final String? bearerToken = accessToken is UserAccessToken
        ? AppConstants.accessToken
        : accessToken is SpecialAccessToken
        ? accessToken.token
        : null;

    final Map<String, dynamic> newHeaders = Map<String, dynamic>.from(
      options?.headers ?? {},
    );

    if (bearerToken != null) {
      newHeaders["Authorization"] = 'Bearer $bearerToken';
    }

    return (options ?? Options()).copyWith(headers: newHeaders);
  }

  /// A central method that executes all API calls and safely maps any
  /// thrown Exception/Error into an app-specific [Failure].
  Future<Either<Failure, Response<T>>> _request<T>(
    Future<Response<T>> Function() requestCallable,
  ) async {
    try {
      final response = await requestCallable();
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, String>> uploadImage({
    required String fullPath,
    required File image,
    required CancelToken cancelToken,
    required AccessTokenType accessToken,
  }) async {
    final data = await image.readAsBytes();

    try {
      final Response result = await dio.post(
        "${ServerEndPoints.supabaseUrl}/storage/v1/object/${ServerEndPoints.supabaseBucketName}/$fullPath",
        options: Options(
          headers: {
            "Content-Type":
                lookupMimeType(image.path) ?? "application/octet-stream",
            "Authorization": 'Bearer ${SecureApiKeys.supabaseKey}',
          },
        ),
        data: Stream.fromIterable([data]),
        cancelToken: cancelToken,
      );

      if (result.statusCode == 200 || result.statusCode == 201) {
        final url =
            "${ServerEndPoints.supabaseUrl}/storage/v1/object/public/${ServerEndPoints.supabaseBucketName}/$fullPath";
        return Right(url);
      }

      return Left(UnknownFailure("$result"));
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Map<String, dynamic> firestoreValue(dynamic value) {
    if (value == null) return {"nullValue": null};

    if (value is String) return {"stringValue": value};

    if (value is int) return {"integerValue": value};

    if (value is double) return {"doubleValue": value};

    if (value is num) return {"doubleValue": value.toDouble()};

    if (value is bool) return {"booleanValue": value};

    if (value is DateTime) {
      return {"timestampValue": value.toUtc().toIso8601String()};
    }

    if (value is typed_data.Uint8List) {
      return {"bytesValue": base64Encode(value)};
    }

    if (value is LatLng) {
      return {
        "geoPointValue": {
          "latitude": value.latitude,
          "longitude": value.longitude,
        },
      };
    }

    if (value is Map<String, dynamic>) {
      return {
        "mapValue": {"fields": _toFirestoreFields(value)},
      };
    }

    if (value is List) {
      return {
        "arrayValue": {"values": value.map((e) => firestoreValue(e)).toList()},
      };
    }

    // fallback لأي نوع غير معروف
    return {"stringValue": value.toString()};
  }

  Map<String, dynamic> _toFirestoreFields(Map<String, dynamic> data) {
    final Map<String, dynamic> result = {};
    data.forEach((key, value) {
      result[key] = firestoreValue(value);
    });
    return result;
  }

  dynamic fromFirestoreValue(Map<String, dynamic> map) {
    // Null
    if (map.containsKey("nullValue")) return null;

    // String
    if (map.containsKey("stringValue")) return map["stringValue"]?.toString();

    // Integer
    if (map.containsKey("integerValue")) {
      final value = map["integerValue"];
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    // Double
    if (map.containsKey("doubleValue")) {
      final value = map["doubleValue"];
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // numberValue (Firestore standard)
    if (map.containsKey("numberValue")) {
      final value = map["numberValue"];
      if (value is int || value is double) return value;
      if (value is String) return num.tryParse(value) ?? 0;
      return 0;
    }

    // Boolean
    if (map.containsKey("booleanValue")) {
      final value = map["booleanValue"];
      if (value is bool) return value;
      if (value is String) return value.toLowerCase() == 'true';
      return false;
    }

    // Timestamp
    if (map.containsKey("timestampValue")) {
      final value = map["timestampValue"];
      if (value is String) {
        return DateTime.parse(value);
      }
      if (value is DateTime) return value;
      return null;
    }

    // Bytes
    if (map.containsKey("bytesValue")) {
      final value = map["bytesValue"];
      if (value is String) return base64Decode(value);
      return null;
    }

    // GeoPoint
    if (map.containsKey("geoPointValue")) {
      final gp = map["geoPointValue"];
      if (gp is Map<String, dynamic>) {
        final lat = gp["latitude"];
        final lng = gp["longitude"];

        return LatLng(
          lat is num ? lat.toDouble() : double.tryParse(lat.toString()) ?? 0.0,
          lng is num ? lng.toDouble() : double.tryParse(lng.toString()) ?? 0.0,
        );
      }

      return const LatLng(0.0, 0.0);
    }

    // Map
    if (map.containsKey("mapValue")) {
      final fields = map["mapValue"]["fields"] ?? {};
      final safeFields = Map<String, dynamic>.from(fields);
      return safeFields.map((k, v) => MapEntry(k, fromFirestoreValue(v)));
    }

    // Array
    if (map.containsKey("arrayValue")) {
      final list = map["arrayValue"]["values"] ?? [];
      return list.map((e) => fromFirestoreValue(e)).toList();
    }

    return null;
  }

  static const _firestoreAlphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  String firestoreAutoId([int length = 20]) {
    final rand = Random.secure(); // أقوى من Random العادي
    return List.generate(
      length,
      (_) => _firestoreAlphabet[rand.nextInt(_firestoreAlphabet.length)],
    ).join();
  }

  Future<Either<Failure, LoginOrSignUpResultModel>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required CancelToken cancelToken,
    required bool isBrand,
  }) async {
    final Map<String, dynamic> data = {
      "email": email,
      "password": password,
      "returnSecureToken": true,
    };

    try {
      final Response result = await dio.post(
        "https://identitytoolkit.googleapis.com/v1/accounts:signUp",
        data: data,
        queryParameters: {
          "key": isBrand
              ? SecureApiKeys.brandsWepApiKey
              : SecureApiKeys.wepApiKey,
        },
        cancelToken: cancelToken,
      );

      final LoginOrSignUpResultModel loginModel =
          LoginOrSignUpResultModel.fromJson(result.data);

      return Right(loginModel);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<ProductModel?> fetchProduct({
    required String partition,
    required String brand,
    required String category,
    required String productId,
    required CancelToken cancelToken,
  }) async {
    final result = await get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/$partition/$brand/${ServerEndPoints.productsCollection}/$category/${ServerEndPoints.productsCollection}/$productId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) {
        if (failure.isRetryable) {
          throw FailureMapper.toException(failure);
        }
        return null;
      },
      (response) {
        final fields = response.data["fields"] as Map<String, dynamic>;
        final normalMapValues = fields.map(
          (k, v) => MapEntry(k, fromFirestoreValue(v)),
        );
        return ProductModel.fromJson(normalMapValues);
      },
    );
  }
}
