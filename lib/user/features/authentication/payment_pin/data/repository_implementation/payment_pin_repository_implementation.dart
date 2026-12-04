import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';

import '../data_source/remote/remote_data_source_abstraction.dart';
import '../../domain/repository_abstraction/payment_pin_repository_abstraction.dart';

class PaymentPinRepositoryImplementation
    implements PaymentPinRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  PaymentPinRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, Unit>> setPin({
    required String pin,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = <String, dynamic>{
      'fields': <String, dynamic>{
        UserModel.pinEndPoint: FirestoreMapper.firestoreValue(pin),
      },
    };

    final Either<Failure, Response> response = await remoteDataSourceAbstraction
        .setPin(data: data, userId: userId, cancelToken: cancelToken);

    if (response.isLeft()) {
      final Failure failure = response.swap().getOrElse(
        () => throw StateError('Expected a PIN update failure'),
      );
      return Left(failure);
    }

    response.getOrElse(
      () => throw StateError('Expected a PIN update response'),
    );
    return Right(unit);
  }
}
