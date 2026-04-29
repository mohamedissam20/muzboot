import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/firestore_mapper.dart';
import 'package:shopping/user/features/brands/data/data_source/brands_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/brands/data/models/brand_model.dart';

import '../../../../core/failures/failure_mapper.dart';

class BrandsRemoteDataSourceImplementation
    implements BrandsRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  const BrandsRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, List<BrandModel>>> getBrands({
    required String partitionId,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Response> result = await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}/$partitionId/${ServerEndPoints.brandsCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => Left(FailureMapper.fromObject(failure)),
      (Response response) {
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
      },
    );
  }
}
