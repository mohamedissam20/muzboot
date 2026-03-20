import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CreateBrandStates extends Equatable {
  static const _unset = Object();

  final LoadingState startLoading;
  final bool isPreferToWriteState;
  final String? userTextLocation;
  final bool isVerifiedLocation;

  const CreateBrandStates({
    required this.startLoading,
    required this.isPreferToWriteState,
    required this.userTextLocation,
    required this.isVerifiedLocation,
  });

  factory CreateBrandStates.initial() {
    return CreateBrandStates(
      startLoading: Loading(),
      isPreferToWriteState: false,
      userTextLocation: null,
      isVerifiedLocation: true,
    );
  }

  CreateBrandStates copyWith({
    LoadingState? startLoading,
    bool? isPreferToWriteState,
    Object? userTextLocation = _unset,
    bool? isVerifiedLocation,
  }) {
    return CreateBrandStates(
      startLoading: startLoading ?? this.startLoading,
      isPreferToWriteState: isPreferToWriteState ?? this.isPreferToWriteState,
      userTextLocation: userTextLocation == _unset
          ? this.userTextLocation
          : userTextLocation as String?,
      isVerifiedLocation: isVerifiedLocation ?? this.isVerifiedLocation,
    );
  }

  @override
  List<Object?> get props => [
    startLoading,
    isPreferToWriteState,
    userTextLocation,
    isVerifiedLocation,
  ];
}
