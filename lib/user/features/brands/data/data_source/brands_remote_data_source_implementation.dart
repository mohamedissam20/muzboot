import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brands/data/data_source/brands_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

// I want to test access token expiration handling in my code

class BrandsRemoteDataSourceImplementation
    implements BrandsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  const BrandsRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, List<BrandModel>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> result = await dioHelper.get(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}",
      jwt: JwtType.stored,
      cancelToken: cancelToken,
    );

    return result.fold((Failure failure) => Left(failure), (Response response) {
      List brands = response.data["documents"] ?? [];

      List<BrandModel> finalBrands = brands.map((banner) {
        final Map<String, dynamic> docFields = banner['fields'];
        final Map<String, dynamic> normalMapValues = docFields.map(
          (String k, v) =>
              MapEntry(k.toString(), FirestoreMapper.fromFirestoreValue(v)),
        );
        return BrandModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalBrands);
    });
  }
}
