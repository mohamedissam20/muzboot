import 'package:equatable/equatable.dart';
import 'package:shopping/shared/app_constants.dart';

class CreateBrandStates extends Equatable {
  final LoadingState startLoading;

  const CreateBrandStates({required this.startLoading});

  factory CreateBrandStates.initial() {
    return CreateBrandStates(startLoading: Loading());
  }

  CreateBrandStates copyWith({LoadingState? startLoading}) {
    return CreateBrandStates(startLoading: startLoading ?? this.startLoading);
  }

  @override
  List<Object?> get props => [startLoading];
}
