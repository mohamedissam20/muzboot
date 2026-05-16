import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/images_builder/controller/images_builder_states.dart';

class ImagesBuilderCubit extends Cubit<ImagesBuilderState> {
  ImagesBuilderCubit() : super(ImagesBuilderState.initial());

  PageController pageController = PageController();

  void selectImage(int selectedImageIndex) {
    emit(state.copyWith(selectedImage: selectedImageIndex));
  }
}