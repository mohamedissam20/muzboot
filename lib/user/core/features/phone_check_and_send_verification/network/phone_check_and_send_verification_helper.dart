import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/failures/failure_mapper.dart';
import '../../../../../shared/network_services/server_end_points.dart';
import '../../get_user_data/data/models/user_model.dart';


class PhoneCheckAndSendVerificationHelper {
  final Dio dio;

  PhoneCheckAndSendVerificationHelper({required this.dio});

  Future<Either<Failure, String>> postDataToSendWhatsappVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {
    final String smsCode = '${100000 + Random().nextInt(900000)}';

    final Map<String, dynamic> data = {
      'phone_number_or_group_id': fullPhoneNumberWithPlusAndCountryKey
          .replaceFirst('+', ''),
      'is_group': false,
      'message': "the code is -> $smsCode",
    };

    try {
      await dio.post(
        "https://mywhinlite.p.rapidapi.com/sendmsg",
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'x-rapidapi-key':
                'f2abac5799mshf94882c226b6de1p14752ejsn7531abf57720',
            'x-rapidapi-host': 'mywhinlite.p.rapidapi.com',
          },
        ),
        cancelToken: cancelToken,
      );

      return Right(smsCode);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

  Future<Either<Failure, bool>> checkPhoneExistence({
    required String phone,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "structuredQuery": {
        "from": [
          {"collectionId": ServerEndPoints.usersCollection},
        ],
        "where": {
          "fieldFilter": {
            "field": {"fieldPath": UserModel.phoneEndPoint},
            "op": "EQUAL",
            "value": {"stringValue": phone},
          },
        },
      },
    };

    try {
      final Response result = await dio.post(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents:runQuery",
        data: data,
        cancelToken: cancelToken,
      );

      final dataList = result.data as List<dynamic>? ?? [];

      final bool exists = dataList.any((e) {
        return e is Map<String, dynamic> && e.containsKey('document');
      });

      return Right(exists);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
