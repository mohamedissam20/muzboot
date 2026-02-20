import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../../../../user/features/edit_profile/presentation/controller/edit_profile_cubit.dart';
import 'name_form_field_states.dart';

class NameFormFieldCubit extends Cubit<NameFormFieldStates> {
  NameFormFieldCubit() : super(NameFormFieldStates.initial());

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();
  bool shake = false;

  bool isFirstTime = true;

  @override
  void emit(NameFormFieldStates state) {
    if (isClosed) return;
    super.emit(state);
  }

  @override
  Future<void> close() {
    controller.dispose();
    focusNode.dispose();
    return super.close();
  }

  void start({String? initialValue}){
    if(initialValue != null){
      controller.text = initialValue;
    }
  }

  void onFieldChange({EditProfileCubit? editProfileCubit,String? userActualValue}){

    handleSaveIfEditProfileScreen(editProfileCubit: editProfileCubit,userActualValue: userActualValue,);

    if(!isFirstTime)
    {
      if(formKey.currentState != null)
      {
        if(formKey.currentState!.validate())
        {
          emit(
            state.copyWith(
              isValidField: true,
            ),
          );
        }
        else{
          emit(
            state.copyWith(
              isValidField: false,
            ),
          );
        }
      }
    }
  }

  void handleSaveIfEditProfileScreen({EditProfileCubit? editProfileCubit,String? userActualValue}){
    if(userActualValue != null && editProfileCubit != null) {
      if(controller.text.trim() == userActualValue){
        editProfileCubit.setCanSaveValue(value: !editProfileCubit.canNotSaveCheck());
      }
      else{
        editProfileCubit.setCanSaveValue(value: true);
      }
    }
  }

  void onSubmitInvalidForm() {
    if(isFirstTime) isFirstTime = false;

    shake = true;
    emit(
      state.copyWith(
        isValidField: false,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      shake = false;
    });
  }

  void onFieldSubmitted({required FocusNode? nextFocus,required BuildContext context}){
    if(formKey.currentState != null)
    {
      if(formKey.currentState!.validate()){
        nextFocus == null ?
        FocusScope.of(context).unfocus()
            :
        FocusScope.of(context).requestFocus(nextFocus);
      }
      else{
        onSubmitInvalidForm();
      }
    }
  }
}