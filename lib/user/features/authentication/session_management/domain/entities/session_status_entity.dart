import 'package:equatable/equatable.dart';

class SessionStatusEntity extends Equatable {
  final bool isLoggedIn;

  const SessionStatusEntity({required this.isLoggedIn});

  @override
  List<Object?> get props => [isLoggedIn];
}
