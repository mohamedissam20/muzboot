import 'package:equatable/equatable.dart';

class TrzEntity extends Equatable {
  final bool trz;

  const TrzEntity({required this.trz,});

  @override
  List<Object?> get props => [trz];
}