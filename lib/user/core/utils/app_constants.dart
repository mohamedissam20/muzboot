import 'package:dartz/dartz.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/injection_container.dart' as user_di;
import 'package:sqflite/sqflite.dart';
import 'package:video_player/video_player.dart';

class AppConstants {
  static Database? database;

  static double formFieldsAndButtonsHeight = 40.r;

  static bool? isIOS;
  static bool? isPhoneWidth;
  static bool? isNormalHeight;

  static String? accessToken;
  static String? refreshToken;

  static List<String> verifiedPhones = [];
  static List<String> verifiedEmails = [];

  static Map<String, int> verifiedEmailTimes = {};
  static Map<String, int> verifiedPhoneTimes = {};

  static String expiredText = "Expired";
  static String untilStocksLastText = "Until stocks last";

  static late VideoPlayerController splashVideoController;
  static late Future<void> splashVideoInitializationFuture;

  static Future<void> initializeGlobalVideoController() async {
    splashVideoController = VideoPlayerController.asset(
      'assets/videos/splash.mp4',
    );
    splashVideoInitializationFuture = splashVideoController.initialize();
    await splashVideoInitializationFuture;
  }

  static CacheHelper cacheHelper = user_di.sl<CacheHelper>();
  static SecureStorageHelper secureStorageHelper = user_di
      .sl<SecureStorageHelper>();
  static AppCubit appCubit = user_di.sl<AppCubit>();

  static UserEntity? user;

  static Future<Either<Failure, Unit>> saveRefreshedToken(
    String? token, {
    SecureStorageHelper? storage,
  }) async {
    if (token == null || token.isEmpty) return const Right(unit);

    final SecureStorageHelper storageHelper = storage ?? secureStorageHelper;
    final Either<Failure, bool> storedResult = await storageHelper.containsKey(
      key: storageHelper.refreshTokenEndPoint,
    );
    if (storedResult.isLeft()) {
      final Failure failure = storedResult.swap().getOrElse(
        () => throw StateError('Expected a refresh-token lookup failure'),
      );
      return Left(failure);
    }

    final bool isStored = storedResult.getOrElse(() => false);
    if (isStored) {
      final Either<Failure, Unit> saveResult = await storageHelper.saveData(
        key: storageHelper.refreshTokenEndPoint,
        value: token,
      );
      if (saveResult.isLeft()) {
        final Failure failure = saveResult.swap().getOrElse(
          () => throw StateError('Expected a refreshed-token storage failure'),
        );
        return Left(failure);
      }
    }

    refreshToken = token;
    return const Right(unit);
  }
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
  const ErrorButton(this.message, [this.nextPageToken]);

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
