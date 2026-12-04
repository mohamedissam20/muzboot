import 'package:equatable/equatable.dart';

class CreateAccountResultEntity extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String createdId;
  final String? imageUrl;

  const CreateAccountResultEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.createdId,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [accessToken, refreshToken, createdId, imageUrl];
}
