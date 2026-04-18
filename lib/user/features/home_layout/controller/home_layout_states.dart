import 'package:equatable/equatable.dart';

import '../../../core/utils/app_constants.dart';

class HomeLayoutStates extends Equatable {
  static const _unset = Object();

  final LoadingState loadingState;
  final String? image;
  final String? firstname;
  final String? lastname;
  final String? writtenLocation;
  final bool logOuting;

  const HomeLayoutStates({
    required this.loadingState,
    required this.image,
    required this.firstname,
    required this.lastname,
    required this.writtenLocation,
    required this.logOuting,
  });

  factory HomeLayoutStates.initial() {
    return HomeLayoutStates(
      loadingState: SuccessfulLoading(),
      image: AppConstants.user?.image,
      firstname: AppConstants.user?.firstname,
      lastname: AppConstants.user?.lastname,
      writtenLocation: AppConstants.user?.writtenLocation,
      logOuting: false,
    );
  }

  HomeLayoutStates copyWith({
    LoadingState? loadingState,
    Object? image = _unset,
    String? firstname,
    String? lastname,
    String? writtenLocation,
    bool? logOuting,
  }) {
    return HomeLayoutStates(
      loadingState: loadingState ?? this.loadingState,
      image: image == _unset ? this.image : image as String?,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      writtenLocation: writtenLocation ?? this.writtenLocation,
      logOuting: logOuting ?? this.logOuting,
    );
  }

  @override
  List<Object?> get props => [
    loadingState,
    image,
    firstname,
    lastname,
    writtenLocation,
    logOuting,
  ];
}
