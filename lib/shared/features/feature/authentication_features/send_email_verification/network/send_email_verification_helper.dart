import 'dart:math';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';

class SendEmailVerificationHelper{
  final Dio dio;
  SendEmailVerificationHelper({required this.dio});

  Future<Either<Failure,String>> postDataToSendEmailVerification({
    required String email,
    required CancelToken cancelToken,
  }) async {

    final String subject = 'verify your account';
    final String name = "trz";
    final String serviceId = 'service_sdhe0vx';
    final String templateId = "template_wi5w5xw";
    final String publicKey = "LmR-tmIWPxtTS1ZuJ";
    final String smsCode = '${100000 + Random().nextInt(900000)}';

    final Map<String, dynamic> data =  {
      "service_id": serviceId,
      "template_id": templateId,
      "user_id": publicKey,
      "template_params": {
        'my_name': name,
        "to_email": email,
        "message": smsCode,
        "subject": subject,
      },
    };

    try{
      await dio.post(
        "https://api.emailjs.com/api/v1.0/email/send",
        options: Options(
          headers: {
            "Content-Type": "application/json",
          }
        ),
        data: data,
        cancelToken: cancelToken,
      );

      return Right(smsCode);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}
