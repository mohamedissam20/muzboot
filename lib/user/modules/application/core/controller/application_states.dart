import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';

class ApplicationStates extends Equatable {
  final bool isLoggingOut;

  const ApplicationStates({this.isLoggingOut = false});

  factory ApplicationStates.initial() {
    return const ApplicationStates();
  }

  ApplicationStates copyWith({bool? isLoggingOut}) {
    return ApplicationStates(isLoggingOut: isLoggingOut ?? this.isLoggingOut);
  }

  @override
  List<Object?> get props => <Object?>[isLoggingOut];
}

class ApplicationLogoutFailureState extends ApplicationStates {
  final Failure failure;

  const ApplicationLogoutFailureState({required this.failure});

  @override
  List<Object?> get props => <Object?>[...super.props, failure];
}

class NavigateToAuthenticationAfterLogout extends ApplicationStates {
  final LogoutResultEntity logoutResult;

  const NavigateToAuthenticationAfterLogout({required this.logoutResult});

  @override
  List<Object?> get props => <Object?>[...super.props, logoutResult];
}
