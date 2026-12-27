import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/modules/application/core/entities_and_models/user_profile/gender_type.dart';

import '../repository_abstraction/basic_info_repository_abstraction.dart';

class SaveBasicInfoUseCase {
  final BasicInfoRepositoryAbstraction basicInfoRepositoryAbstraction;

  SaveBasicInfoUseCase({required this.basicInfoRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) {
    return basicInfoRepositoryAbstraction.saveBasicInfo(
      firstname: firstname,
      lastname: lastname,
      age: age,
      gender: gender,
      cancelToken: cancelToken,
    );
  }
}
