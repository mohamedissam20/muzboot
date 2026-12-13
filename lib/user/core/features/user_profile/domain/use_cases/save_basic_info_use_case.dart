import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/gender_type.dart';
import '../repository_abstraction/user_profile_repository_abstraction.dart';

class SaveBasicInfoUseCase {
  final UserProfileRepositoryAbstraction userProfileRepositoryAbstraction;

  SaveBasicInfoUseCase({required this.userProfileRepositoryAbstraction});

  Future<Either<Failure, Unit>> call({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  }) {
    return userProfileRepositoryAbstraction.saveBasicInfo(
      firstname: firstname,
      lastname: lastname,
      age: age,
      gender: gender,
      cancelToken: cancelToken,
    );
  }
}
