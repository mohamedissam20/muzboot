import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import '../../../../../shared/shared_entities_and_models/partition/partition_model.dart';

abstract class HomeRemoteDataSourceAbstraction {
  Future<List<BannersWithRealOfferValues>> getBanners({
    required String? accessToken,
    required CancelToken cancelToken,
  });
  Future<List<RealValuesAbstractClass>> getTopRated({
    required String? accessToken,
    required CancelToken cancelToken,
  });
  Future<List<PartitionModel>> getPartitions({
    required String? accessToken,
    required CancelToken cancelToken,
  });
}

