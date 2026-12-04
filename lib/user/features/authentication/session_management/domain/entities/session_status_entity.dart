import 'package:equatable/equatable.dart';

class SessionStatusEntity extends Equatable {
  final bool isLoggedIn;
  final bool hasRememberedAccount;

  const SessionStatusEntity({
    required this.isLoggedIn,
    required this.hasRememberedAccount,
  });

  @override
  List<Object?> get props => [isLoggedIn, hasRememberedAccount];
}
