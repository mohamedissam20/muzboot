import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/gender_type.dart';

abstract class BasicInfoRepositoryAbstraction {
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  });
}
