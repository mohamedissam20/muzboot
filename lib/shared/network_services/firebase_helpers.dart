import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';
import '../secure/secure_api_keys.dart';
import '../shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_model.dart';

mixin ToFirestoreValueMixin {
  Map<String, dynamic> firestoreValue(dynamic value) {
    if (value == null) return {"nullValue": null};

    if (value is String) return {"stringValue": value};

    if (value is int) return {"integerValue": value};

    if (value is double) return {"doubleValue": value};

    if (value is num) return {"doubleValue": value.toDouble()};

    if (value is bool) return {"booleanValue": value};

    if (value is DateTime)
      return {"timestampValue": value.toUtc().toIso8601String()};

    if (value is Uint8List) return {"bytesValue": base64Encode(value)};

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
}

mixin FromFirestoreValueMixin {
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
}

mixin FirestoreAutoIdMixin {
  static const _firestoreAlphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  String firestoreAutoId([int length = 20]) {
    final rand = Random.secure(); // أقوى من Random العادي
    return List.generate(
      length,
      (_) => _firestoreAlphabet[rand.nextInt(_firestoreAlphabet.length)],
    ).join();
  }
}

mixin SignUpWithEmailAndPasswordMixin {
  Future<Either<Failure, LoginOrSignUpResultModel>> signUpWithEmailAndPassword({
    required Dio dio,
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
        options: Options(headers: {"Content-Type": "application/json"}),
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
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
