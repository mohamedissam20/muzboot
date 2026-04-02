import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/data/data_source/get_likes_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/network/get_likes_helper.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

class GetLikesRemoteDataSourceImplementation
    implements GetLikesRemoteDataSourceAbstraction {
  final GetLikesHelper getLikesHelper;

  GetLikesRemoteDataSourceImplementation({required this.getLikesHelper});

  @override
  Future<List<AddressHeadersAbstractClass>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, List<AddressHeadersAbstractClass>> result =
        await getLikesHelper.getLikes(
          accessToken: accessToken,
          userId: userId,
          cancelToken: cancelToken,
        );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (List<AddressHeadersAbstractClass> likes) => likes,
    );
  }
}
