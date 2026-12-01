import 'package:equatable/equatable.dart';

class SupabaseLogoutResultEntity extends Equatable {
  final bool remoteRevocationConfirmed;

  const SupabaseLogoutResultEntity({required this.remoteRevocationConfirmed});

  @override
  List<Object?> get props => [remoteRevocationConfirmed];
}
