import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/network_services/firebase_helpers.dart';
import 'package:shopping/shared/network_services/server_end_points.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/cart_item.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/offer/cart_offer_model.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/cart/product/cart_product_model.dart';

import '../app_constants.dart';
import '../failures/failure_abstract_class.dart';
import '../failures/failure_mapper.dart';

class GetCartItemsHelper with FromFirestoreValueMixin{
  final Dio dio;
  const GetCartItemsHelper({required this.dio});

  Future<Either<Failure,List<CartItem>>> getCartItems({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) async {

    try{
      final Response result = await dio.get(
        "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
        options: Options(
            headers: {
              "Authorization" : 'Bearer $accessToken'
            }
        ),
        cancelToken: cancelToken,
      );

      List cartItems = result.data["documents"] ?? [];

      List<CartItem> finalCartItems = cartItems.map((cartItem){
        final Map<String,dynamic> docFields = cartItem['fields'];
        final Map<String,dynamic> normalMapValues = docFields.map((String k, v) => MapEntry(k.toString(), fromFirestoreValue(v)));
        if(normalMapValues[AppConstants.isOfferCheckToHelpLikesAndCartAndSearchAndTopRated] == true){
          return CartOfferModel.fromJson(normalMapValues);
        }
        else{
          return CartProductModel.fromJson(normalMapValues);
        }
      }).toList();

      return Right(finalCartItems);

    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }

}