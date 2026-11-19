import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shopping/user/core/features/item/presentation/widgets/images_builder/controller/images_builder_states.dart';

import 'handlers/images_builder_handler.dart';

class ImagesBuilderCubit extends Cubit<ImagesBuilderState> {
  late final ImagesBuilderHandler imagesBuilderHandler;

  ImagesBuilderCubit() : super(ImagesBuilderState.initial()) {
    imagesBuilderHandler = ImagesBuilderHandler(this);
  }

  @override
  void emit(ImagesBuilderState state) {
    if (isClosed) return;
    super.emit(state);
  }

  PageController pageController = PageController();

  @override
  Future<void> close() async {
    pageController.dispose();
    await super.close();
  }

  void selectImage(int selectedImageIndex) =>
      imagesBuilderHandler.selectImage(selectedImageIndex);
}