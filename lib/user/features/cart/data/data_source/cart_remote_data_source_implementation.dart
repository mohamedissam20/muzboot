import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/services/remote/shared_repository_implementation_methods.dart';
import 'package:shopping/user/features/cart/data/data_source/cart_remote_data_source_abstraction.dart';

class CartRemoteDataSourceImplementation
    implements CartRemoteDataSourceAbstraction {
  final DioHelper dioHelper;
  final SharedRepositoryImplementationMethods
  sharedRepositoryImplementationMethods;
  const CartRemoteDataSourceImplementation({
    required this.dioHelper,
    required this.sharedRepositoryImplementationMethods,
  });

  @override
  Future<Either<AppError, Response>> getCartItems({
    required String userId,
    required CancelToken cancelToken,
  }) async {
    // --- Step 1: Fetch raw cart items from Firestore ---
    return await dioHelper.getAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }

  @override
  Future<Either<AppError, Response>> removeItemFromCart({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.deleteAppError(
      url:
          "https://firestore.googleapis.com/v1/projects/${ServerEndPoints.projectId}/databases/(default)/documents/${ServerEndPoints.usersCollection}/$userId/${ServerEndPoints.cartCollection}/$itemId",
      accessToken: UserAccessToken(),
      cancelToken: cancelToken,
    );
  }
}
