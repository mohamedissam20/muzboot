import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/app_cubit/controller/app_cubit.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/dependency_injection/injection_container.dart' as user_di;
import 'package:sqflite/sqflite.dart';

class AppConstants {
  static Database? database;

  static double formFieldsAndButtonsHeight = 40.r;

  static bool? isIOS;
  static bool? isPhoneWidth;
  static bool? isNormalHeight;

  static List<String> verifiedPhones = [];
  static List<String> existedPhones = [];
  static List<String> verifiedEmails = [];
  static List<String> existedEmails = [];

  static Map<String, int> verifiedEmailTimes = {};
  static Map<String, int> verifiedPhoneTimes = {};

  static String expiredText = "Expired";
  static String untilStocksLastText = "Until stocks last";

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

  @override
  List<Object?> get props => [nextPageToken];
}

class HideButton extends LoadMoreButtonStatus {
  const HideButton();
}

class LoadingButton extends LoadMoreButtonStatus {
  const LoadingButton();
}

class ErrorButton extends LoadMoreButtonStatus {
  final String message;
  final String? nextPageToken;
  const ErrorButton(this.message, [this.nextPageToken]);

  @override
  List<Object?> get props => [message, nextPageToken];
}

sealed class LoadingState extends Equatable {
  const LoadingState();

  @override
  List<Object?> get props => [];
}

class Loading extends LoadingState {
  const Loading();
}

class SuccessfulLoading extends LoadingState {
  const SuccessfulLoading();
}

class FailureLoading extends LoadingState {
  final String message;
  const FailureLoading(this.message);

  @override
  List<Object?> get props => [message];
}
