import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../../shared/failures/failure_abstract_class.dart';
import '../repository_abstraction/add_to_cart_repository_abstraction.dart';

class IncreaseCartOfferQuantityUseCase{
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const IncreaseCartOfferQuantityUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,Unit>> call({required String accessToken,required String cartId,required int totalQuantity,required String userId,required CancelToken cancelToken,})=> repositoryAbstraction.increaseCartOfferQuantity(accessToken: accessToken, cartId: cartId,totalQuantity: totalQuantity,userId: userId,cancelToken: cancelToken);
}