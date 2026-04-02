import 'dart:math';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';


class SendWhatsappVerificationHelper{
  final Dio dio;
  SendWhatsappVerificationHelper({required this.dio});

  Future<Either<Failure,String>> postDataToSendWhatsappVerification({
    required String fullPhoneNumberWithPlusAndCountryKey,
    required CancelToken cancelToken,
  }) async {

    final String smsCode = '${100000 + Random().nextInt(900000)}';

    final Map<String,dynamic> data = {
      'phone_number_or_group_id': fullPhoneNumberWithPlusAndCountryKey.replaceFirst('+', ''),
      'is_group': false,
      'message': "the code is -> $smsCode",
    };

    try{

      await dio.post(
        "https://mywhinlite.p.rapidapi.com/sendmsg",
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'x-rapidapi-key': 'f2abac5799mshf94882c226b6de1p14752ejsn7531abf57720',
            'x-rapidapi-host': 'mywhinlite.p.rapidapi.com',
          }
        ),
        cancelToken: cancelToken,
      );

      return Right(smsCode);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }


}
