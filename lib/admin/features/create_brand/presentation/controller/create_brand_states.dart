import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CreateBrandStates extends Equatable {
  static const _unset = Object();

  final LoadingState startLoading;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateBrandStates({
    required this.startLoading,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  factory CreateBrandStates.initial() {
    return CreateBrandStates(
      startLoading: Loading(),
      userTextLocation: null,
      isVerifiedLocation: true,
    );
  }

  CreateBrandStates copyWith({
    LoadingState? startLoading,
    Object? userTextLocation = _unset,
    bool? isVerifiedLocation,
  }) {
    return CreateBrandStates(
      startLoading: startLoading ?? this.startLoading,
      userTextLocation: userTextLocation == _unset
          ? this.userTextLocation
          : userTextLocation as String?,
      isVerifiedLocation: isVerifiedLocation ?? this.isVerifiedLocation,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    userTextLocation,
    isVerifiedLocation,
  ];
}
