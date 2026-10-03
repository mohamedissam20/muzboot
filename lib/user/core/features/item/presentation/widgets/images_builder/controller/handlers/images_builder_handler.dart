import '../images_builder_cubit.dart';

class ImagesBuilderHandler {
  final ImagesBuilderCubit _cubit;

  ImagesBuilderHandler(this._cubit);

  void selectImage(int selectedImageIndex) {
    if (_cubit.isClosed) return;
    _cubit.emit(_cubit.state.copyWith(selectedImage: selectedImageIndex));
  }
}
