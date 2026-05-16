import 'package:equatable/equatable.dart';

class ImagesBuilderState extends Equatable {
  final int selectedImage;

  const ImagesBuilderState({required this.selectedImage});

  factory ImagesBuilderState.initial() => ImagesBuilderState(selectedImage: 0);

  ImagesBuilderState copyWith({int? selectedImage}) {
    return ImagesBuilderState(
      selectedImage: selectedImage ?? this.selectedImage,
    );
  }

  @override
  List<Object?> get props => [selectedImage];
}
