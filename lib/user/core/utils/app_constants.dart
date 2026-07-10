import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/features/user_data/domain/emtities/user_entity.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:video_player/video_player.dart';

import '../../features/cart/domain/entities/cart_item_with_real_values.dart';
import '../features/item/domain/entities/offer_entities/offer_with_real_products_values.dart';

class AppConstants {
  static double formFieldsAndButtonsHeight = 40.r;

  static bool? isIOS;
  static bool? isPhoneWidth;
  static bool? isNormalHeight;

  static String? accessToken;
  static String? refreshToken;

  static List<String> verifiedPhones = [];
  static List<String> verifiedEmails = [];

  static Map<String,int> verifiedEmailTimes = {};
  static Map<String,int> verifiedPhoneTimes = {};

  static const String isOfferCheckToHelpLikesAndCartAndSearchAndTopRated =
      "is_offer";

  static String expiredText = "Expired";
  static String untilStocksLastText = "Until stocks last";

  static String offerDateInlineCondition({required theOffer}) {
    if (theOffer is OfferWithRealProductsValues) {
      return theOffer.offerExpirationDate == null
          ? untilStocksLastText
          : (DateTime(
                  theOffer.offerExpirationDate!.year,
                  theOffer.offerExpirationDate!.month,
                  theOffer.offerExpirationDate!.day,
                  theOffer.offerExpirationDate!.hour,
                  theOffer.offerExpirationDate!.minute,
                  theOffer.offerExpirationDate!.second,
                ).isBefore(DateTime.now()) ||
                DateTime(
                  theOffer.offerExpirationDate!.year,
                  theOffer.offerExpirationDate!.month,
                  theOffer.offerExpirationDate!.day,
                  theOffer.offerExpirationDate!.hour,
                  theOffer.offerExpirationDate!.minute,
                  theOffer.offerExpirationDate!.second,
                ).isAtSameMomentAs(DateTime.now()))
          ? expiredText
          : () {
              final expirationDate = DateTime(
                theOffer.offerExpirationDate!.year,
                theOffer.offerExpirationDate!.month,
                theOffer.offerExpirationDate!.day,
                theOffer.offerExpirationDate!.hour,
                theOffer.offerExpirationDate!.minute,
                theOffer.offerExpirationDate!.second,
              );
              final duration = expirationDate.difference(DateTime.now());
              return '${duration.inHours.toString().padLeft(2, '0')}:'
                  '${(duration.inMinutes % 60).toString().padLeft(2, '0')}:'
                  '${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
            }();
    } else if (theOffer is CartOfferWithRealProductValues) {
      return theOffer.offerWithRealProductsValues.offerExpirationDate == null
          ? untilStocksLastText
          : (DateTime(
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .year,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .month,
                  theOffer.offerWithRealProductsValues.offerExpirationDate!.day,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .hour,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .minute,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .second,
                ).isBefore(DateTime.now()) ||
                DateTime(
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .year,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .month,
                  theOffer.offerWithRealProductsValues.offerExpirationDate!.day,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .hour,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .minute,
                  theOffer
                      .offerWithRealProductsValues
                      .offerExpirationDate!
                      .second,
                ).isAtSameMomentAs(DateTime.now()))
          ? expiredText
          : () {
              final expirationDate = DateTime(
                theOffer.offerWithRealProductsValues.offerExpirationDate!.year,
                theOffer.offerWithRealProductsValues.offerExpirationDate!.month,
                theOffer.offerWithRealProductsValues.offerExpirationDate!.day,
                theOffer.offerWithRealProductsValues.offerExpirationDate!.hour,
                theOffer
                    .offerWithRealProductsValues
                    .offerExpirationDate!
                    .minute,
                theOffer
                    .offerWithRealProductsValues
                    .offerExpirationDate!
                    .second,
              );
              final duration = expirationDate.difference(DateTime.now());
              return '${duration.inHours.toString().padLeft(2, '0')}:'
                  '${(duration.inMinutes % 60).toString().padLeft(2, '0')}:'
                  '${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
            }();
    }
    return "";
  }

  static late VideoPlayerController splashVideoController;
  static late Future<void> splashVideoInitializationFuture;

  static Future<void> initializeGlobalVideoController() async {
    splashVideoController = VideoPlayerController.asset('assets/videos/splash.mp4');
    splashVideoInitializationFuture = splashVideoController.initialize();
    await splashVideoInitializationFuture;
  }

  static CacheHelper cacheHelper = user_di.sl<CacheHelper>();
  static SecureStorageHelper secureStorageHelper = user_di
      .sl<SecureStorageHelper>();
  static AppCubit appCubit = user_di.sl<AppCubit>();

  static UserEntity? user;
}

abstract class LoadMoreButtonStatus extends Equatable {
  const LoadMoreButtonStatus();
  @override
  List<Object?> get props => [];
}

class ShowButton extends LoadMoreButtonStatus {
  final String nextPageToken;
  const ShowButton({required this.nextPageToken});
}

class HideButton extends LoadMoreButtonStatus {}

class LoadingButton extends LoadMoreButtonStatus {}

class ErrorButton extends LoadMoreButtonStatus {
  final String message;
  final String? nextPageToken;
  const ErrorButton(this.message,[this.nextPageToken]);

  @override
  List<Object?> get props => [];
}

sealed class LoadingState extends Equatable {
  const LoadingState();

  @override
  List<Object?> get props => [];
}

class Loading extends LoadingState {}

class SuccessfulLoading extends LoadingState {}

class FailureLoading extends LoadingState {
  final String message;
  const FailureLoading(this.message);

  @override
  List<Object?> get props => [message];
}
