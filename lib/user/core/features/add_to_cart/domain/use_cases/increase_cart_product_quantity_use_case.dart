import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/add_to_cart/domain/reposetory_abstraction/add_to_cart_repository_abstraction.dart';

class IncreaseCartProductQuantityUseCase{
  final AddToCartRepositoryAbstraction repositoryAbstraction;
  const IncreaseCartProductQuantityUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,Unit>> call({required String accessToken,required String cartId,required int totalQuantity,required String userId,required CancelToken cancelToken,})=> repositoryAbstraction.increaseCartProductQuantity(accessToken: accessToken, cartId: cartId,totalQuantity: totalQuantity,userId: userId,cancelToken: cancelToken);
}