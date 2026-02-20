import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';

import '../shared_entities_and_models/partition/partition_model.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class GetPartitionsHelper with FromFirestoreValueMixin{
  final Dio dio;
  GetPartitionsHelper({required this.dio});

  Future<Either<Failure,List<PartitionModel>>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  }) async {

    try{
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.partitionsCollection}",
        options: accessToken == null ? null : Options(
          headers: {
            "Authorization" : 'Bearer $accessToken'
          },
        ),
        cancelToken: cancelToken,
      );

      List partitions = result.data["documents"] ?? [];

      List<PartitionModel> finalPartitions = partitions.map((banner){
        final Map<String,dynamic> docFields = banner['fields']; 
        final Map<String,dynamic> normalMapValues = docFields.map((String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
        return PartitionModel.fromJson(normalMapValues);
      }).toList();

      return Right(finalPartitions);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}