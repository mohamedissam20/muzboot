import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/data/data_source/submit_offer_remote_data_source_abstraction.dart';
import 'package:shopping/shared/network_services/submit_offer_helper.dart';
import 'package:shopping/user/core/features/item/data/models/offers_models/offer_model.dart';

import '../../../../../user/core/failures/failure_abstract_class.dart';
import '../../../../../user/core/failures/failure_mapper.dart';

class SubmitOfferRemoteDataSourceImplementation
    implements SubmitOfferRemoteDataSourceAbstraction {
  final SubmitOfferHelper submitOfferHelper;

  const SubmitOfferRemoteDataSourceImplementation({
    required this.submitOfferHelper,
  });

  @override
  Future<Unit> submitOffer({
    required String? accessToken,
    required OfferModel offerModel,
    required CancelToken cancelToken,
  }) async {
    final Either<AppError, Unit> result = await submitOfferHelper.submitOffer(
      accessToken: accessToken,
      offerModel: offerModel,
      cancelToken: cancelToken,
    );

    return result.fold(
      (AppError failure) => /*throw FailureMapper.toException(failure)*/ throw Exception(),
      (_) => unit,
    );
  }
}
