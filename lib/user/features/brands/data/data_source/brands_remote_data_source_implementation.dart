import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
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
      accessToken: /*UserAccessToken()*/SpecialAccessToken(
        "eyJhbGciOiJSUzI1NiIsImtpZCI6Ijg2OGU0YWNlMGI2NTE2ZDM2YjlmNTZkZThjZTQ5Nzg4ZmNjZGFjNDMiLCJ0eXAiOiJKV1QifQ.eyJpc3MiOiJodHRwczovL3NlY3VyZXRva2VuLmdvb2dsZS5jb20vZnVybml0dXJlLTFhMDA1IiwiYXVkIjoiZnVybml0dXJlLTFhMDA1IiwiYXV0aF90aW1lIjoxNzc4MDIzOTUzLCJ1c2VyX2lkIjoiVkpLbXRDOHBXTGYxazdGcWRvNWszbGYxTkZ4MiIsInN1YiI6IlZKS210QzhwV0xmMWs3RnFkbzVrM2xmMU5GeDIiLCJpYXQiOjE3NzgwMzA3NTMsImV4cCI6MTc3ODAzNDM1MywiZW1haWwiOiJtb290cnoyMEBnbWFpbC5jb20iLCJlbWFpbF92ZXJpZmllZCI6ZmFsc2UsImZpcmViYXNlIjp7ImlkZW50aXRpZXMiOnsiZW1haWwiOlsibW9vdHJ6MjBAZ21haWwuY29tIl19LCJzaWduX2luX3Byb3ZpZGVyIjoicGFzc3dvcmQifX0.o7A2vtUDbp2rBg8kqBFvBj9SeDyyBYngKgM54gDO2e3vFS8107nd8XizQAp5AUKji1JCbZ6nbuAuNZ8AgMv05RomHq0nL99ml0YX9izQykF5aNNY9eSEVmwhhHH2YpMwusoVCW28OxEgn--n3JSc6qQSACqbmhAvatCLyrg4Dr_lhpWWwLdQ8lq-xxyp1MamHmVQqzi3Y7jeSF62cGUx20Kep9YQHyOf5fUjzvvgwMviZqiM48HKbBZ5JZqfNzjC2Hama6UR4-t_D8AfvVaQJH9y3F30amBdZREhg4VrpJarahGhrfNfbgvTIvvD4yyZJrok5oxM55kjFEP0j75N6g"
      ),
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
