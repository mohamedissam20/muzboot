import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_model.dart';

import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class CheckProductExistenceHelper{
  final Dio dio;
  const CheckProductExistenceHelper({required this.dio});

  Future<Either<Failure,bool>> checkProductExistence({required String accessToken,required ProductAddressHeadersModel productAddressHeaders,required CancelToken cancelToken}) async {
    try {
      await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints
            .projectId}/databases/(default)/documents/${ServerEndPoints
            .partitionsCollection}/${productAddressHeaders.productPartition}/${ServerEndPoints
            .brandsCollection}/${productAddressHeaders.productBrand}/${ServerEndPoints
            .categoriesCollection}/${productAddressHeaders.productCategory}/${ServerEndPoints
            .productsCollection}/${productAddressHeaders.productId}",
        options: Options(
          headers: {
            "Authorization": 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
      );

      return Right(true);
    } on DioException catch(e){
      final response = e.response;
      final status = response?.statusCode;
      if (status == 404){
        return Right(false);
      }
      else{
        return Left(FailureMapper.fromException(e));
      }
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}